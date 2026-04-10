import AVFoundation
import Foundation

/// Captures audio from the device microphone and produces PCM buffers
/// suitable for WhisperKit transcription (16kHz mono Float32).
@Observable
final class AudioCaptureService {
    enum State {
        case idle
        case capturing
        case paused
        case error(String)
    }

    private(set) var state: State = .idle

    private let audioEngine = AVAudioEngine()
    private let bufferDuration: TimeInterval = 6.0
    private let overlapDuration: TimeInterval = 1.0
    private let sampleRate: Double = 16000.0

    /// Accumulated audio samples for the current buffer window.
    private var accumulatedSamples: [Float] = []
    private let samplesPerBuffer: Int
    private let overlapSamples: Int

    /// Called when a complete audio buffer is ready for transcription.
    var onBufferReady: (([Float]) -> Void)?

    init() {
        samplesPerBuffer = Int(bufferDuration * sampleRate)
        overlapSamples = Int(overlapDuration * sampleRate)
    }

    func requestPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            AVAudioApplication.requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }

    func startCapture() throws {
        let inputNode = audioEngine.inputNode
        let inputFormat = inputNode.outputFormat(forBus: 0)

        let targetFormat = AVAudioFormat(
            commonFormat: .pcmFormatFloat32,
            sampleRate: sampleRate,
            channels: 1,
            interleaved: false
        )!

        guard let converter = AVAudioConverter(from: inputFormat, to: targetFormat) else {
            state = .error("Failed to create audio converter")
            return
        }

        accumulatedSamples.removeAll()
        accumulatedSamples.reserveCapacity(samplesPerBuffer)

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: inputFormat) { [weak self] buffer, _ in
            self?.processInputBuffer(buffer, converter: converter)
        }

        try audioEngine.start()
        state = .capturing
    }

    func stopCapture() {
        audioEngine.inputNode.removeTap(onBus: 0)
        audioEngine.stop()
        accumulatedSamples.removeAll()
        state = .idle
    }

    func pauseCapture() {
        audioEngine.pause()
        state = .paused
    }

    func resumeCapture() throws {
        try audioEngine.start()
        state = .capturing
    }

    private func processInputBuffer(_ buffer: AVAudioPCMBuffer, converter: AVAudioConverter) {
        let outputFrameCapacity = AVAudioFrameCount(
            Double(buffer.frameLength) * sampleRate / buffer.format.sampleRate
        )
        guard outputFrameCapacity > 0 else { return }

        guard let convertedBuffer = AVAudioPCMBuffer(
            pcmFormat: converter.outputFormat,
            frameCapacity: outputFrameCapacity
        ) else { return }

        var error: NSError?
        var inputConsumed = false
        converter.convert(to: convertedBuffer, error: &error) { _, outStatus in
            if inputConsumed {
                outStatus.pointee = .noDataNow
                return nil
            }
            inputConsumed = true
            outStatus.pointee = .haveData
            return buffer
        }

        guard error == nil,
              let channelData = convertedBuffer.floatChannelData?[0] else { return }

        let samples = Array(UnsafeBufferPointer(
            start: channelData,
            count: Int(convertedBuffer.frameLength)
        ))

        accumulatedSamples.append(contentsOf: samples)

        if accumulatedSamples.count >= samplesPerBuffer {
            let bufferToSend = Array(accumulatedSamples.prefix(samplesPerBuffer))
            onBufferReady?(bufferToSend)

            // Keep overlap samples for continuity across buffer boundaries
            let keepFrom = samplesPerBuffer - overlapSamples
            accumulatedSamples = Array(accumulatedSamples.suffix(from: keepFrom))
        }
    }
}
