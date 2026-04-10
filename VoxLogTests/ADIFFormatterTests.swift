import Testing
@testable import VoxLog

struct ADIFFormatterTests {
    let formatter = ADIFFormatter()

    @Test func formatsHeader() {
        let session = POTASession()
        session.operatorCallsign = "NY4I"
        session.parkReference = "K-1234"

        let result = formatter.formatLog(entries: [], session: session)
        #expect(result.contains("<ADIF_VER:5>3.1.4"))
        #expect(result.contains("<PROGRAMID:6>VoxLog"))
        #expect(result.contains("<EOH>"))
    }

    @Test func formatsQSOWithPOTAFields() {
        let session = POTASession()
        session.operatorCallsign = "NY4I"
        session.parkReference = "K-1234"
        session.frequency = "14.260"
        session.mode = "SSB"

        let entry = QSOEntry(
            callsign: "W1AW",
            frequency: "14.260",
            band: "20m",
            mode: "SSB",
            rstSent: "59",
            rstReceived: "59"
        )

        let result = formatter.formatLog(entries: [entry], session: session)

        #expect(result.contains("<STATION_CALLSIGN:4>NY4I"))
        #expect(result.contains("<MY_SIG:4>POTA"))
        #expect(result.contains("<MY_SIG_INFO:6>K-1234"))
        #expect(result.contains("<CALL:4>W1AW"))
        #expect(result.contains("<BAND:3>20m"))
        #expect(result.contains("<MODE:3>SSB"))
        #expect(result.contains("<RST_SENT:2>59"))
        #expect(result.contains("<EOR>"))
    }

    @Test func includesSIGFieldsWhenHunterHasPark() {
        let session = POTASession()
        session.operatorCallsign = "NY4I"
        session.parkReference = "K-1234"

        let entry = QSOEntry(
            callsign: "W1AW",
            frequency: "14.260",
            band: "20m",
            mode: "SSB",
            sigInfo: "K-5678"
        )

        let result = formatter.formatLog(entries: [entry], session: session)
        #expect(result.contains("<SIG:4>POTA"))
        #expect(result.contains("<SIG_INFO:6>K-5678"))
    }

    @Test func omitsSIGFieldsWhenNoPark() {
        let session = POTASession()
        session.operatorCallsign = "NY4I"
        session.parkReference = "K-1234"

        let entry = QSOEntry(
            callsign: "W1AW",
            frequency: "14.260",
            band: "20m",
            mode: "SSB"
        )

        let result = formatter.formatLog(entries: [entry], session: session)
        #expect(!result.contains("<SIG_INFO"))
    }
}
