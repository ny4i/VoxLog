import Foundation

/// A single QSO (contact) logged during a POTA activation.
struct QSOEntry: Identifiable, Codable {
    let id: UUID
    var callsign: String
    var dateTime: Date
    var frequency: String
    var band: String
    var mode: String
    var rstSent: String
    var rstReceived: String
    /// Their park reference (if they're also a POTA activator)
    var sigInfo: String

    init(
        id: UUID = UUID(),
        callsign: String,
        dateTime: Date = Date(),
        frequency: String,
        band: String,
        mode: String,
        rstSent: String = "59",
        rstReceived: String = "59",
        sigInfo: String = ""
    ) {
        self.id = id
        self.callsign = callsign
        self.dateTime = dateTime
        self.frequency = frequency
        self.band = band
        self.mode = mode
        self.rstSent = rstSent
        self.rstReceived = rstReceived
        self.sigInfo = sigInfo
    }
}
