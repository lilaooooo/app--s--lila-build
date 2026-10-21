import SwiftData
import Foundation
import os

// SPEC.md section 3 & 8:
// - SwiftData store with FileProtectionType.complete (P2)
// - isExcludedFromBackup by default (P9)
// - No analytics, OSLog with private interpolation only (P5)

private let logger = Logger(subsystem: "app.settle", category: "storage")

enum Persistence {

    /// All SwiftData model types in the schema.
    static let models: [any PersistentModel.Type] = [
        UserProfile.self,
        SettleCase.self,
        Document.self,
        Letter.self,
        Deadline.self,
    ]

    /// The store URL inside Application Support.
    static var storeURL: URL {
        let dir = FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("SettleData", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("Settle.store")
    }

    /// Build the container with complete file protection and backup exclusion.
    static func makeContainer() throws -> ModelContainer {
        let schema = Schema(models)
        let config = ModelConfiguration(
            "Settle",
            schema: schema,
            url: storeURL,
            allowsSave: true
        )

        let container = try ModelContainer(for: schema, configurations: [config])

        // P2: complete file protection on the store file
        applyFileProtection(at: storeURL)
        // Also protect the WAL and SHM
        applyFileProtection(at: storeURL.appendingPathExtension("wal"))
        applyFileProtection(at: storeURL.appendingPathExtension("shm"))

        // P9: exclude from device backup
        excludeFromBackup(at: storeURL)
        excludeFromBackup(at: storeURL.deletingLastPathComponent())

        logger.info("Model container ready at \(storeURL.path, privacy: .private)")
        return container
    }

    // MARK: - File attributes

    static func applyFileProtection(at url: URL) {
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        do {
            try FileManager.default.setAttributes(
                [.protectionKey: FileProtectionType.complete],
                ofItemAtPath: url.path
            )
        } catch {
            logger.error("Failed to set file protection: \(error.localizedDescription, privacy: .public)")
        }
    }

    static func excludeFromBackup(at url: URL) {
        var resourceURL = url
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        do {
            try resourceURL.setResourceValues(values)
        } catch {
            logger.error("Failed to exclude from backup: \(error.localizedDescription, privacy: .public)")
        }
    }
}
