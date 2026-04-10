import SwiftUI

struct LogListView: View {
    var log: POTALog
    var session: POTASession

    private let timeFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "HH:mm:ss"
        df.timeZone = TimeZone(identifier: "UTC")
        return df
    }()

    var body: some View {
        NavigationStack {
            Group {
                if log.entries.isEmpty {
                    ContentUnavailableView(
                        "No QSOs Logged",
                        systemImage: "list.bullet",
                        description: Text("Logged contacts will appear here.")
                    )
                } else {
                    List {
                        ForEach(log.entries.reversed()) { entry in
                            HStack {
                                Text(entry.callsign)
                                    .font(.headline.monospaced())

                                Spacer()

                                VStack(alignment: .trailing) {
                                    Text(timeFormatter.string(from: entry.dateTime) + " UTC")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    Text("\(entry.band) \(entry.mode)")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .onDelete { offsets in
                            log.removeEntry(at: offsets)
                        }
                    }
                }
            }
            .navigationTitle("QSO Log (\(log.entries.count))")
            .toolbar {
                if !log.entries.isEmpty {
                    ToolbarItem(placement: .destructiveAction) {
                        Button("Clear", role: .destructive) {
                            log.clearLog()
                        }
                    }
                }
            }
        }
    }
}
