import SwiftData
import UserNotifications
import os

// SPEC.md P8: "Delete everything" removes the store, all files, Keychain items
// and pending notifications, then returns to A1.

private let logger = Logger(subsystem: "app.settle", category: "delete")

enum DeleteEverything {

    /// Nuclear option. Wipes all user data from the device.
    /// The caller is responsible for resetting the UI to the welcome screen.
    @MainActor
    static func execute(container: ModelContainer) async {
        // 1. Delete all SwiftData objects
        let context = container.mainContext
        do {
            try context.delete(model: Letter.self)
            try context.delete(model: Document.self)
            try context.delete(model: Deadline.self)
            try context.delete(model: SettleCase.self)
            try context.delete(model: UserProfile.self)
            try context.save()
        } catch {
            logger.error("Failed to delete SwiftData models: \(error.localizedDescription, privacy: .public)")
        }

        // 2. Delete all files
        FileStore.shared.deleteAll()

        // 3. Delete Keychain
        KeychainStore.deleteAll()

        // 4. Cancel all pending notifications
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()

        logger.info("Delete everything: complete")
    }
}
