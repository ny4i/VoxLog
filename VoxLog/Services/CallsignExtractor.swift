import Foundation

/// Extracts amateur radio callsigns from transcription text using
/// direct regex matching and NATO phonetic alphabet decoding.
struct CallsignExtractor {

    /// Extract callsign candidates from raw transcript text.
    func extract(from text: String) -> [CallsignCandidate] {
        var candidates: [CallsignCandidate] = []

        // Pass 1: Direct regex match for callsign-like tokens
        candidates.append(contentsOf: extractDirect(from: text))

        // Pass 2: NATO phonetic alphabet sequences
        candidates.append(contentsOf: extractFromNATO(from: text))

        // Deduplicate, keeping highest confidence
        return deduplicateCandidates(candidates)
    }

    // MARK: - Direct Regex Extraction

    /// Matches tokens that look like callsigns (e.g., "W1AW", "NY4I").
    /// US pattern: 1-2 letter prefix from [AKNW], 1 digit, 1-3 letter suffix.
    /// International pattern: 1-3 char prefix, digit, 1-4 letter suffix.
    private func extractDirect(from text: String) -> [CallsignCandidate] {
        let upperText = text.uppercased()

        // US callsign pattern
        let usPattern = "\\b([AKNW][A-Z]?[0-9][A-Z]{1,3})\\b"
        // Broader international pattern
        let intlPattern = "\\b([A-Z]{1,2}[0-9][A-Z]{1,4})\\b"

        var candidates: [CallsignCandidate] = []

        for pattern in [usPattern, intlPattern] {
            guard let regex = try? NSRegularExpression(pattern: pattern) else { continue }
            let range = NSRange(upperText.startIndex..., in: upperText)
            let matches = regex.matches(in: upperText, range: range)

            for match in matches {
                guard let matchRange = Range(match.range(at: 1), in: upperText) else { continue }
                let callsign = String(upperText[matchRange])

                // Filter out common false positives
                guard !isCommonWord(callsign) else { continue }

                let confidence = isUSCallsign(callsign) ? 0.9 : 0.7
                candidates.append(CallsignCandidate(
                    callsign: callsign,
                    confidence: confidence,
                    source: .directMatch
                ))
            }
        }

        return candidates
    }

    // MARK: - NATO Phonetic Decoding

    /// Detects sequences of NATO phonetic words and assembles callsigns.
    /// Example: "whiskey one alpha whiskey" → "W1AW"
    private func extractFromNATO(from text: String) -> [CallsignCandidate] {
        let words = text.lowercased()
            .components(separatedBy: .whitespaces)
            .filter { !$0.isEmpty }

        var candidates: [CallsignCandidate] = []
        var currentSequence: [Character] = []
        var sequenceStartIndex = 0

        for (index, word) in words.enumerated() {
            if let char = natoToChar(word) {
                if currentSequence.isEmpty {
                    sequenceStartIndex = index
                }
                currentSequence.append(char)
            } else {
                if let candidate = assembleCallsign(from: currentSequence) {
                    candidates.append(candidate)
                }
                currentSequence.removeAll()
            }
        }

        // Check final sequence
        if let candidate = assembleCallsign(from: currentSequence) {
            candidates.append(candidate)
        }

        return candidates
    }

    /// Attempt to form a valid callsign from a sequence of decoded characters.
    private func assembleCallsign(from chars: [Character]) -> CallsignCandidate? {
        guard chars.count >= 3 else { return nil }

        let callsign = String(chars).uppercased()

        // Must contain at least one digit and letters
        let hasDigit = callsign.contains(where: \.isNumber)
        let hasLetter = callsign.contains(where: \.isLetter)
        guard hasDigit && hasLetter else { return nil }

        // Check if it matches a callsign pattern
        let usPattern = "^[AKNW][A-Z]?[0-9][A-Z]{1,3}$"
        let intlPattern = "^[A-Z]{1,2}[0-9][A-Z]{1,4}$"

        let isValid = callsign.range(of: usPattern, options: .regularExpression) != nil
            || callsign.range(of: intlPattern, options: .regularExpression) != nil

        guard isValid else { return nil }
        guard !isCommonWord(callsign) else { return nil }

        return CallsignCandidate(
            callsign: callsign,
            confidence: 0.8,
            source: .natoPhonetic
        )
    }

    // MARK: - NATO Alphabet Mapping

    /// Map a spoken word to its NATO phonetic character.
    private func natoToChar(_ word: String) -> Character? {
        natoAlphabet[word] ?? numberWords[word]
    }

    /// Standard NATO phonetic alphabet plus common ham radio variants.
    private let natoAlphabet: [String: Character] = [
        "alpha": "A", "alfa": "A",
        "bravo": "B",
        "charlie": "C",
        "delta": "D",
        "echo": "E",
        "foxtrot": "F",
        "golf": "G",
        "hotel": "H",
        "india": "I",
        "juliet": "J", "juliett": "J",
        "kilo": "K",
        "lima": "L",
        "mike": "M",
        "november": "N",
        "oscar": "O",
        "papa": "P",
        "quebec": "Q",
        "romeo": "R",
        "sierra": "S",
        "tango": "T",
        "uniform": "U",
        "victor": "V",
        "whiskey": "W", "whisky": "W",
        "x-ray": "X", "xray": "X",
        "yankee": "Y",
        "zulu": "Z",
    ]

    /// Number words including ham radio "niner" variant.
    private let numberWords: [String: Character] = [
        "zero": "0", "oh": "0",
        "one": "1",
        "two": "2",
        "three": "3",
        "four": "4",
        "five": "5",
        "six": "6",
        "seven": "7",
        "eight": "8",
        "nine": "9", "niner": "9",
    ]

    // MARK: - Filtering

    /// Words that match callsign regex but aren't callsigns.
    private func isCommonWord(_ text: String) -> Bool {
        let falsePositives: Set<String> = [
            "AM", "AN", "AT", "AX", "NO", "OK", "ON", "OR", "UP",
            "CQ", "QSO", "QRZ", "QSL", "QTH", "QRM", "QRN", "QSB",
        ]
        return falsePositives.contains(text)
    }

    private func isUSCallsign(_ text: String) -> Bool {
        text.range(of: "^[AKNW][A-Z]?[0-9][A-Z]{1,3}$", options: .regularExpression) != nil
    }

    // MARK: - Deduplication

    private func deduplicateCandidates(_ candidates: [CallsignCandidate]) -> [CallsignCandidate] {
        var seen: [String: CallsignCandidate] = [:]
        for candidate in candidates {
            if let existing = seen[candidate.callsign] {
                if candidate.confidence > existing.confidence {
                    seen[candidate.callsign] = candidate
                }
            } else {
                seen[candidate.callsign] = candidate
            }
        }
        return Array(seen.values).sorted { $0.confidence > $1.confidence }
    }
}
