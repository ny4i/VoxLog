import Foundation
import WhisperKit

/// Wraps WhisperKit for on-device speech-to-text transcription.
/// Handles model lifecycle and audio buffer processing.
@Observable
final class TranscriptionService {
    enum State {
        case unloaded
        case loading
        case ready
        case transcribing
        case error(String)
    }

    private(set) var state: State = .unloaded
    private(set) var segments: [TranscriptionSegment] = []

    private var whisperKit: WhisperKit?

    /// The WhisperKit model to use. base.en is the recommended balance
    /// of accuracy and speed for English-only ham radio audio.
    private let modelName = "openai_whisper-base.en"

    func loadModel() async {
        state = .loading
        do {
            whisperKit = try await WhisperKit(model: modelName)
            state = .ready
        } catch {
            state = .error("Model load failed: \(error.localizedDescription)")
        }
    }

    /// Transcribe a buffer of Float32 audio samples (16kHz mono).
    func transcribe(audioSamples: [Float]) async -> String? {
        guard let whisperKit, case .ready = state else { return nil }

        state = .transcribing
        defer { state = .ready }

        do {
            let results = try await whisperKit.transcribe(audioArray: audioSamples)
            let text = results.map(\.text).joined(separator: " ").trimmingCharacters(in: .whitespaces)

            if !text.isEmpty {
                let segment = TranscriptionSegment(text: text, timestamp: Date())
                segments.append(segment)
            }

            return text.isEmpty ? nil : text
        } catch {
            state = .error("Transcription failed: \(error.localizedDescription)")
            return nil
        }
    }

    func clearSegments() {
        segments.removeAll()
    }
}
