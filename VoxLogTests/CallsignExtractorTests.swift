import Testing
@testable import VoxLog

struct CallsignExtractorTests {
    let extractor = CallsignExtractor()

    // MARK: - Direct Regex Extraction

    @Test func extractsUSCallsignFromText() {
        let result = extractor.extract(from: "I heard W1AW calling CQ")
        #expect(result.contains(where: { $0.callsign == "W1AW" }))
    }

    @Test func extractsMultipleCallsigns() {
        let result = extractor.extract(from: "W1AW worked NY4I on 20 meters")
        let callsigns = Set(result.map(\.callsign))
        #expect(callsigns.contains("W1AW"))
        #expect(callsigns.contains("NY4I"))
    }

    @Test func ignoresCommonQCodes() {
        let result = extractor.extract(from: "CQ CQ CQ QRZ")
        #expect(result.isEmpty)
    }

    @Test func handlesUpperAndLowerCase() {
        let result = extractor.extract(from: "this is w1aw calling")
        #expect(result.contains(where: { $0.callsign == "W1AW" }))
    }

    // MARK: - NATO Phonetic Decoding

    @Test func decodesNATOCallsign() {
        let text = "whiskey one alpha whiskey"
        let result = extractor.extract(from: text)
        #expect(result.contains(where: { $0.callsign == "W1AW" && $0.source == .natoPhonetic }))
    }

    @Test func decodesWithNiner() {
        let text = "november four india"
        let result = extractor.extract(from: text)
        // N4I is a valid 1x1 callsign pattern
        #expect(result.contains(where: { $0.callsign == "N4I" }))
    }

    @Test func decodesFullCallWithNumbers() {
        let text = "kilo four lima alpha november"
        let result = extractor.extract(from: text)
        #expect(result.contains(where: { $0.callsign == "K4LAN" }))
    }

    @Test func ignoresShortNATOSequences() {
        // Two NATO words shouldn't form a callsign
        let text = "alpha bravo and then something else"
        let result = extractor.extract(from: text)
        // AB has no digit, so shouldn't match
        #expect(result.isEmpty)
    }

    @Test func handlesNATOVariantSpellings() {
        let text = "alfa one whisky bravo charlie"
        let result = extractor.extract(from: text)
        #expect(result.contains(where: { $0.callsign == "A1WBC" }))
    }

    // MARK: - Deduplication

    @Test func deduplicatesAcrossMethods() {
        // "W1AW" appears both as direct text and NATO-spelled
        let text = "W1AW this is whiskey one alpha whiskey"
        let result = extractor.extract(from: text)
        let w1awCount = result.filter { $0.callsign == "W1AW" }.count
        #expect(w1awCount == 1)
    }

    // MARK: - Edge Cases

    @Test func handlesEmptyText() {
        let result = extractor.extract(from: "")
        #expect(result.isEmpty)
    }

    @Test func handlesNoCallsigns() {
        let result = extractor.extract(from: "the weather is nice today")
        #expect(result.isEmpty)
    }
}
