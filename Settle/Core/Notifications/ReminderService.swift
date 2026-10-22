import UserNotifications
import SwiftData
import os

// SPEC.md section 9:
// - Local notifications only, no push server.
// - Deadline: 7 days before 09:00, 2 days before 09:00, on the day 08:00.
// - Document expiry: 6 months before.
// - Closing a deadline cancels its pending reminders.
// - P7: lock-screen shows office+date only (or nothing). Never content/amounts/numbers.
// - Keep nearest 60 pending, reschedule on each launch.

private let logger = Logger(subsystem: "app.settle", category: "reminders")

enum ReminderService {

    // MARK: - Schedule deadline reminders

    @MainActor
    static func scheduleDeadlineReminders(
        for deadline: Deadline,
        lockScreenDetail: LockScreenDetail
    ) async {
        guard let dueOn = deadline.dueOn else { return }

        let center = UNUserNotificationCenter.current()
        cancelReminders(ids: deadline.reminderIDs)

        let offsets: [(days: Int, hour: Int, label: String)] = [
            (7, 9, "7 days left"),
            (2, 9, "2 days left"),
            (0, 8, "Today"),
        ]

        var ids: [String] = []

        for offset in offsets {
            guard let fireDate = Calendar.current.date(byAdding: .day, value: -offset.days, to: dueOn) else { continue }
            guard fireDate > .now else { continue }

            let id = "deadline-\(deadline.id.uuidString)-\(offset.days)"
            let content = buildContent(
                office: deadline.office ?? "Office",
                daysLabel: offset.label,
                dueDate: dueOn,
                lockScreenDetail: lockScreenDetail
            )

            var components = Calendar.current.dateComponents([.year, .month, .day], from: fireDate)
            components.hour = offset.hour
            components.minute = 0

            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)

            do {
                try await center.add(request)
                ids.append(id)
            } catch {
                logger.error("Failed to schedule reminder: \(error.localizedDescription, privacy: .public)")
            }
        }

        deadline.reminderIDs = ids
    }

    // MARK: - Schedule document expiry reminder

    static func scheduleExpiryReminder(
        for document: Document,
        lockScreenDetail: LockScreenDetail
    ) async {
        guard let expiry = document.expiresOn else { return }
        guard let fireDate = Calendar.current.date(byAdding: .month, value: -6, to: expiry),
              fireDate > .now else { return }

        let center = UNUserNotificationCenter.current()
        let id = "expiry-\(document.id.uuidString)"

        let content = UNMutableNotificationContent()
        switch lockScreenDetail {
        case .officeAndDate:
            content.title = "\(document.title) expires soon"
            content.body = "Expiry: \(expiry.formatted(date: .abbreviated, time: .omitted))"
        case .hidden:
            content.title = "Document reminder"
            content.body = ""
        }
        content.sound = .default
        content.userInfo = ["documentID": document.id.uuidString]

        var components = Calendar.current.dateComponents([.year, .month, .day], from: fireDate)
        components.hour = 9

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)

        do {
            try await center.add(request)
        } catch {
            logger.error("Failed to schedule expiry reminder: \(error.localizedDescription, privacy: .public)")
        }
    }

    // MARK: - Cancel

    static func cancelReminders(ids: [String]) {
        guard !ids.isEmpty else { return }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
    }

    // MARK: - Prune to 60 nearest (SPEC: iOS allows 64, keep nearest 60)

    static func pruneToNearest60() async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests()
        guard pending.count > 60 else { return }

        let sorted = pending.sorted { a, b in
            nextFireDate(a) < nextFireDate(b)
        }
        let toRemove = sorted.dropFirst(60).map(\.identifier)
        center.removePendingNotificationRequests(withIdentifiers: Array(toRemove))
        logger.info("Pruned \(toRemove.count, privacy: .public) notifications to stay under 60")
    }

    // MARK: - Content builder (P7)

    static func buildContent(
        office: String,
        daysLabel: String,
        dueDate: Date,
        lockScreenDetail: LockScreenDetail
    ) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()

        switch lockScreenDetail {
        case .officeAndDate:
            content.title = "\(daysLabel) to reply to the \(office)"
            content.body = "Your reply is drafted. Tap to review and approve."
        case .hidden:
            content.title = "Deadline reminder"
            content.body = ""
        }

        content.sound = .default
        return content
    }

    // MARK: - Helpers

    private static func nextFireDate(_ request: UNNotificationRequest) -> Date {
        guard let trigger = request.trigger as? UNCalendarNotificationTrigger,
              let next = trigger.nextTriggerDate() else {
            return .distantFuture
        }
        return next
    }
}
