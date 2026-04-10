import Foundation

/// Formats QSO entries into ADIF (Amateur Data Interchange Format)
/// with POTA-specific fields for upload to pota.app.
struct ADIFFormatter {
    private let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "yyyyMMdd"
        df.timeZone = TimeZone(identifier: "UTC")
        return df
    }()

    private let timeFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "HHmmss"
        df.timeZone = TimeZone(identifier: "UTC")
        return df
    }()

    /// Generate a complete ADIF file for a POTA activation.
    func formatLog(entries: [QSOEntry], session: POTASession) -> String {
        var adif = formatHeader(session: session)
        for entry in entries {
            adif += formatQSO(entry, session: session)
        }
        return adif
    }

    private func formatHeader(session: POTASession) -> String {
        var header = "ADIF Export from VoxLog\n"
        header += field("ADIF_VER", "3.1.4")
        header += field("PROGRAMID", "VoxLog")
        header += field("PROGRAMVERSION", "0.1")
        header += "<EOH>\n\n"
        return header
    }

    private func formatQSO(_ entry: QSOEntry, session: POTASession) -> String {
        var qso = ""
        qso += field("STATION_CALLSIGN", session.operatorCallsign)
        qso += field("MY_SIG", "POTA")
        qso += field("MY_SIG_INFO", session.parkReference)
        qso += field("CALL", entry.callsign)
        qso += field("QSO_DATE", dateFormatter.string(from: entry.dateTime))
        qso += field("TIME_ON", timeFormatter.string(from: entry.dateTime))
        qso += field("FREQ", entry.frequency)
        qso += field("BAND", entry.band)
        qso += field("MODE", entry.mode)
        qso += field("RST_SENT", entry.rstSent)
        qso += field("RST_RCVD", entry.rstReceived)

        if !entry.sigInfo.isEmpty {
            qso += field("SIG", "POTA")
            qso += field("SIG_INFO", entry.sigInfo)
        }

        qso += "<EOR>\n\n"
        return qso
    }

    private func field(_ name: String, _ value: String) -> String {
        "<\(name):\(value.count)>\(value) "
    }
}
