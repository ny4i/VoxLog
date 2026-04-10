import Foundation

/// Manages the QSO log for a POTA activation session.
/// Persists to JSON in the app's documents directory.
@Observable
final class POTALog {
    private(set) var entries: [QSOEntry] = []
    private let fileManager = FileManager.default

    init() {
        loadFromDisk()
    }

    func addEntry(_ entry: QSOEntry) {
        entries.append(entry)
        saveToDisk()
    }

    func removeEntry(at offsets: IndexSet) {
        entries.remove(atOffsets: offsets)
        saveToDisk()
    }

    func clearLog() {
        entries.removeAll()
        saveToDisk()
    }

    // MARK: - Persistence

    private var logFileURL: URL {
        let docs = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        return docs.appendingPathComponent("pota_log.json")
    }

    private func saveToDisk() {
        do {
            let data = try JSONEncoder().encode(entries)
            try data.write(to: logFileURL, options: .atomic)
        } catch {
            print("Failed to save log: \(error)")
        }
    }

    private func loadFromDisk() {
        guard fileManager.fileExists(atPath: logFileURL.path) else { return }
        do {
            let data = try Data(contentsOf: logFileURL)
            entries = try JSONDecoder().decode([QSOEntry].self, from: data)
        } catch {
            print("Failed to load log: \(error)")
        }
    }
}
