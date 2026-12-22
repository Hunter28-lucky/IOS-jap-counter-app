import Foundation

/// Atomic, crash-safe local JSON persistence manager backed by Application Support
/// with a fast backup copy to survive sudden termination and device restarts.
public final class PersistenceManager: @unchecked Sendable {
    private let fileURL: URL
    private let backupURL: URL
    private let writeQueue = DispatchQueue(label: "com.japcounter.persistence", qos: .utility)
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(directory: URL? = nil, filename: String = "jap_counter_data.json") {
        let baseDir: URL
        if let directory {
            baseDir = directory
        } else {
            let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.temporaryDirectory
            baseDir = appSupport.appendingPathComponent("JapCounter", isDirectory: true)
        }

        try? FileManager.default.createDirectory(at: baseDir, withIntermediateDirectories: true)

        self.fileURL = baseDir.appendingPathComponent(filename)
        self.backupURL = baseDir.appendingPathComponent(filename + ".bak")

        let enc = JSONEncoder()
        enc.dateEncodingStrategy = .iso8601
        self.encoder = enc

        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        self.decoder = dec
    }

    /// Loads saved state synchronously on app launch. Falls back to backup file if primary is unreadable.
    public func load() -> AppSnapshot {
        if let primary = readSnapshot(from: fileURL) {
            return primary
        }
        if let backup = readSnapshot(from: backupURL) {
            return backup
        }
        return AppSnapshot()
    }

    /// Asynchronously persists a snapshot off the main thread using atomic file writes.
    public func saveAsync(_ snapshot: AppSnapshot) {
        writeQueue.async { [weak self] in
            self?.writeAtomically(snapshot)
        }
    }

    /// Synchronously flushes a snapshot immediately (used on backgrounding / critical saves).
    public func saveNow(_ snapshot: AppSnapshot) {
        writeQueue.sync {
            writeAtomically(snapshot)
        }
    }

    /// Exports raw JSON data for backup/sharing.
    public func exportJSON(_ snapshot: AppSnapshot) -> Data? {
        try? encoder.encode(snapshot)
    }

    public var storagePath: String {
        fileURL.path
    }

    private func readSnapshot(from url: URL) -> AppSnapshot? {
        guard FileManager.default.fileExists(atPath: url.path),
              let data = try? Data(contentsOf: url),
              let decoded = try? decoder.decode(AppSnapshot.self, from: data) else {
            return nil
        }
        return decoded
    }

    private func writeAtomically(_ snapshot: AppSnapshot) {
        guard let data = try? encoder.encode(snapshot) else { return }
        do {
            // Preserve previous valid copy as backup before replacing primary
            if FileManager.default.fileExists(atPath: fileURL.path) {
                if FileManager.default.fileExists(atPath: backupURL.path) {
                    try? FileManager.default.removeItem(at: backupURL)
                }
                try? FileManager.default.copyItem(at: fileURL, to: backupURL)
            }
            try data.write(to: fileURL, options: [.atomic])
        } catch {
            // Retry direct write if backup rotation hit a transient error
            try? data.write(to: fileURL, options: [.atomic])
        }
    }
}
