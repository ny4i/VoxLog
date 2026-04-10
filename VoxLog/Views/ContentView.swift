import SwiftUI

struct ContentView: View {
    @State private var session = POTASession()
    @State private var log = POTALog()
    @State private var audioService = AudioCaptureService()
    @State private var transcriptionService = TranscriptionService()
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            SessionSetupView(session: session)
                .tabItem { Label("Session", systemImage: "antenna.radiowaves.left.and.right") }
                .tag(0)

            TranscriptionView(
                session: session,
                log: log,
                audioService: audioService,
                transcriptionService: transcriptionService
            )
            .tabItem { Label("Capture", systemImage: "mic.fill") }
            .tag(1)

            LogListView(log: log, session: session)
                .tabItem { Label("Log", systemImage: "list.bullet") }
                .tag(2)

            ExportView(log: log, session: session)
                .tabItem { Label("Export", systemImage: "square.and.arrow.up") }
                .tag(3)
        }
    }
}
