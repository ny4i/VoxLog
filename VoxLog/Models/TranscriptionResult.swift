import Foundation

/// A segment of transcribed audio with timing information.
struct TranscriptionSegment: Identifiable {
    let id = UUID()
    let text: String
    let timestamp: Date
}

/// A callsign candidate extracted from transcription text.
struct CallsignCandidate: Identifiable, Equatable {
    let id = UUID()
    let callsign: String
    let confidence: Double
    let source: ExtractionSource

    enum ExtractionSource: String {
        case directMatch = "direct"
        case natoPhonetic = "nato"
    }

    static func == (lhs: CallsignCandidate, rhs: CallsignCandidate) -> Bool {
        lhs.callsign == rhs.callsign && lhs.source == rhs.source
    }
}
