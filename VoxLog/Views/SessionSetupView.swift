import SwiftUI

struct SessionSetupView: View {
    @Bindable var session: POTASession

    private let modes = ["SSB", "CW", "FM", "AM", "FT8", "FT4"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Operator") {
                    TextField("Your Callsign", text: $session.operatorCallsign)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                }

                Section("Park") {
                    TextField("Park Reference (e.g., K-1234)", text: $session.parkReference)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                }

                Section("Radio") {
                    TextField("Frequency (MHz)", text: $session.frequency)
                        .keyboardType(.decimalPad)

                    Picker("Mode", selection: $session.mode) {
                        ForEach(modes, id: \.self) { mode in
                            Text(mode).tag(mode)
                        }
                    }
                }

                Section("Default RST") {
                    TextField("RST Sent", text: $session.defaultRSTSent)
                        .keyboardType(.numberPad)
                    TextField("RST Received", text: $session.defaultRSTReceived)
                        .keyboardType(.numberPad)
                }

                if session.isConfigured {
                    Section {
                        Label("Session configured — switch to Capture tab",
                              systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                    }
                }
            }
            .navigationTitle("Session Setup")
            .onChange(of: session.frequency) { _, newValue in
                session.band = BandLookup.band(forFrequency: newValue)
            }
        }
    }
}
