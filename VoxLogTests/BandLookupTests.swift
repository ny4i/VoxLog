import Testing
@testable import VoxLog

struct BandLookupTests {
    @Test func maps20mFrequency() {
        #expect(BandLookup.band(forFrequency: "14.260") == "20m")
    }

    @Test func maps40mFrequency() {
        #expect(BandLookup.band(forFrequency: "7.200") == "40m")
    }

    @Test func maps2mFrequency() {
        #expect(BandLookup.band(forFrequency: "146.520") == "2m")
    }

    @Test func returnsEmptyForInvalidFrequency() {
        #expect(BandLookup.band(forFrequency: "abc") == "")
    }

    @Test func returnsEmptyForOutOfRange() {
        #expect(BandLookup.band(forFrequency: "999.0") == "")
    }
}
