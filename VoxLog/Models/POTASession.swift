import Foundation

/// Configuration for a POTA activation session.
@Observable
final class POTASession {
    var operatorCallsign: String = ""
    var parkReference: String = ""
    var frequency: String = "14.260"
    var band: String = "20m"
    var mode: String = "SSB"
    var defaultRSTSent: String = "59"
    var defaultRSTReceived: String = "59"

    var isConfigured: Bool {
        !operatorCallsign.isEmpty && !parkReference.isEmpty
    }
}
