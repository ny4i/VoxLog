import SwiftUI

struct ExportView: View {
    var log: POTALog
    var session: POTASession

    @State private var showingShareSheet = false
    @State private var exportURL: URL?

    private let formatter = ADIFFormatter()

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "square.and.arrow.up.circle")
                    .font(.system(size: 60))
                    .foregroundStyle(.accent)

                Text("Export ADIF")
                    .font(.title2)

                Text("\(log.entries.count) QSOs ready to export")
                    .foregroundStyle(.secondary)

                if !session.isConfigured {
                    Label("Configure session first", systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.orange)
                }

                Button {
                    exportADIF()
                } label: {
                    Label("Export ADIF File", systemImage: "doc.text")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(log.entries.isEmpty || !session.isConfigured)

                Spacer()
            }
            .padding()
            .navigationTitle("Export")
            .sheet(isPresented: $showingShareSheet) {
                if let url = exportURL {
                    ShareSheet(items: [url])
                }
            }
        }
    }

    private func exportADIF() {
        let adifContent = formatter.formatLog(entries: log.entries, session: session)
        let fileName = "\(session.operatorCallsign)_\(session.parkReference)_\(dateStamp()).adi"

        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent(fileName)

        do {
            try adifContent.write(to: fileURL, atomically: true, encoding: .utf8)
            exportURL = fileURL
            showingShareSheet = true
        } catch {
            print("Export failed: \(error)")
        }
    }

    private func dateStamp() -> String {
        let df = DateFormatter()
        df.dateFormat = "yyyyMMdd"
        df.timeZone = TimeZone(identifier: "UTC")
        return df.string(from: Date())
    }
}

/// UIKit share sheet wrapper for SwiftUI.
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
