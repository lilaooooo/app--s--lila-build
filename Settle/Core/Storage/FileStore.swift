import Foundation
import os

// SPEC.md section 3 & 8:
// Files (scans, PDFs) live in Application Support/Documents with
// .completeFileProtection (P2) and isExcludedFromBackup (P9).
// No file data ever leaves the device (P1).

private let logger = Logger(subsystem: "app.settle", category: "filestore")

/// On-device file storage for scanned pages and PDFs.
/// All writes apply complete file protection and backup exclusion.
final class FileStore: @unchecked Sendable {

    static let shared = FileStore()

    let root: URL

    init() {
        let base = FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        root = base.appendingPathComponent("Documents", isDirectory: true)
        try? FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        Persistence.excludeFromBackup(at: root)
    }

    /// Save data to a named file. Returns the file name.
    @discardableResult
    func save(_ data: Data, name: String) throws -> String {
        let url = root.appendingPathComponent(name)
        try data.write(to: url, options: [.completeFileProtection, .atomic])
        Persistence.excludeFromBackup(at: url)
        logger.info("Saved file \(name, privacy: .private), \(data.count) bytes")
        return name
    }

    /// Read a file by name.
    func read(name: String) -> Data? {
        let url = root.appendingPathComponent(name)
        return try? Data(contentsOf: url)
    }

    /// Check whether a file exists.
    func exists(name: String) -> Bool {
        FileManager.default.fileExists(atPath: root.appendingPathComponent(name).path)
    }

    /// Delete a single file.
    func delete(name: String) {
        let url = root.appendingPathComponent(name)
        try? FileManager.default.removeItem(at: url)
    }

    /// Delete every file in the store. Used by "Delete everything" (P8).
    func deleteAll() {
        guard let files = try? FileManager.default.contentsOfDirectory(atPath: root.path) else { return }
        for file in files {
            try? FileManager.default.removeItem(at: root.appendingPathComponent(file))
        }
        logger.info("FileStore: deleted all files")
    }

    /// File protection attribute for test verification (P2).
    func fileProtectionValue(for name: String) -> FileProtectionType? {
        let url = root.appendingPathComponent(name)
        guard let attrs = try? FileManager.default.attributesOfItem(atPath: url.path),
              let protection = attrs[.protectionKey] as? FileProtectionType else {
            return nil
        }
        return protection
    }
}
