import SwiftUI

struct TranscriptionView: View {
    @Bindable var session: POTASession
    var log: POTALog
    @Bindable var audioService: AudioCaptureService
    @Bindable var transcriptionService: TranscriptionService

    @State private var extractor = CallsignExtractor()
    @State private var candidates: [CallsignCandidate] = []
    @State private var selectedCallsign: String = ""
    @State private var isProcessing = false
    @State private var showingLogConfirmation = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                transcriptArea
                Divider()
                candidateBar
                Divider()
                logEntryArea
            }
            .navigationTitle("Capture")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    captureButton
                }
            }
            .task {
                await loadModelIfNeeded()
            }
        }
    }

    // MARK: - Transcript Area

    private var transcriptArea: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 4) {
                    ForEach(transcriptionService.segments) { segment in
                        Text(segment.text)
                            .font(.body)
                            .id(segment.id)
                    }
                }
                .padding()
            }
            .frame(maxHeight: .infinity)
            .onChange(of: transcriptionService.segments.count) { _, _ in
                if let last = transcriptionService.segments.last {
                    proxy.scrollTo(last.id, anchor: .bottom)
                }
            }
        }
    }

    // MARK: - Candidate Bar

    private var candidateBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                if candidates.isEmpty {
                    Text("Listening for callsigns...")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                } else {
                    ForEach(candidates) { candidate in
                        Button {
                            selectedCallsign = candidate.callsign
                        } label: {
                            HStack(spacing: 4) {
                                Text(candidate.callsign)
                                    .font(.headline.monospaced())
                                confidenceIndicator(candidate.confidence)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                selectedCallsign == candidate.callsign
                                    ? Color.accentColor.opacity(0.2)
                                    : Color(.systemGray5)
                            )
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        .frame(height: 50)
    }

    // MARK: - Log Entry Area

    private var logEntryArea: some View {
        HStack {
            TextField("Callsign", text: $selectedCallsign)
                .font(.title2.monospaced())
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)

            Button("Log QSO") {
                logQSO()
            }
            .buttonStyle(.borderedProminent)
            .disabled(selectedCallsign.isEmpty || !session.isConfigured)
        }
        .padding()
    }

    // MARK: - Capture Button

    private var captureButton: some View {
        Button {
            toggleCapture()
        } label: {
            switch audioService.state {
            case .capturing:
                Label("Stop", systemImage: "stop.circle.fill")
                    .foregroundStyle(.red)
            case .idle, .paused:
                Label("Start", systemImage: "mic.circle.fill")
            case .error:
                Label("Error", systemImage: "exclamationmark.circle.fill")
                    .foregroundStyle(.red)
            }
        }
        .disabled(!isReadyToCapture)
    }

    private var isReadyToCapture: Bool {
        switch transcriptionService.state {
        case .ready, .transcribing:
            return true
        default:
            return false
        }
    }

    // MARK: - Actions

    private func loadModelIfNeeded() async {
        if case .unloaded = transcriptionService.state {
            await transcriptionService.loadModel()
        }
    }

    private func toggleCapture() {
        switch audioService.state {
        case .capturing:
            audioService.stopCapture()
        case .idle, .paused:
            audioService.onBufferReady = { samples in
                Task {
                    await processAudioBuffer(samples)
                }
            }
            Task {
                let granted = await audioService.requestPermission()
                guard granted else { return }
                try? audioService.startCapture()
            }
        case .error:
            break
        }
    }

    private func processAudioBuffer(_ samples: [Float]) async {
        guard let text = await transcriptionService.transcribe(audioSamples: samples) else { return }
        let newCandidates = extractor.extract(from: text)
        await MainActor.run {
            for candidate in newCandidates {
                if !candidates.contains(where: { $0.callsign == candidate.callsign }) {
                    candidates.append(candidate)
                }
            }
            // Keep only the most recent candidates
            if candidates.count > 10 {
                candidates = Array(candidates.suffix(10))
            }
        }
    }

    private func logQSO() {
        let entry = QSOEntry(
            callsign: selectedCallsign.uppercased(),
            frequency: session.frequency,
            band: session.band,
            mode: session.mode,
            rstSent: session.defaultRSTSent,
            rstReceived: session.defaultRSTReceived
        )
        log.addEntry(entry)
        selectedCallsign = ""
        candidates.removeAll()
    }

    // MARK: - Helpers

    private func confidenceIndicator(_ confidence: Double) -> some View {
        Circle()
            .fill(confidence >= 0.8 ? .green : confidence >= 0.5 ? .yellow : .red)
            .frame(width: 8, height: 8)
    }
}
