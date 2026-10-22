import EventKit
import os

// SPEC.md B8: "Add all to my calendar" uses EventKit with write-only access.

private let logger = Logger(subsystem: "app.settle", category: "calendar")

enum CalendarService {

    struct DeadlineSnapshot: Sendable {
        var title: String
        var office: String?
        var dueOn: Date?
        var isClosed: Bool
    }

    static func addDeadlines(_ deadlines: [DeadlineSnapshot]) async -> Bool {
        let store = EKEventStore()
        do {
            let granted = try await store.requestWriteOnlyAccessToEvents()
            guard granted else {
                logger.info("Calendar write access denied")
                return false
            }
        } catch {
            logger.error("Calendar access error: \(error.localizedDescription, privacy: .public)")
            return false
        }

        for deadline in deadlines where !deadline.isClosed {
            guard let dueOn = deadline.dueOn else { continue }
            let event = EKEvent(eventStore: store)
            event.title = deadline.title
            if let office = deadline.office {
                event.notes = "Office: \(office)"
            }
            event.startDate = dueOn
            event.endDate = dueOn
            event.isAllDay = true
            event.calendar = store.defaultCalendarForNewEvents

            event.addAlarm(EKAlarm(relativeOffset: -2 * 24 * 60 * 60))

            do {
                try store.save(event, span: .thisEvent)
            } catch {
                logger.error("Failed to save calendar event: \(error.localizedDescription, privacy: .public)")
            }
        }

        do {
            try store.commit()
            return true
        } catch {
            logger.error("Calendar commit failed: \(error.localizedDescription, privacy: .public)")
            return false
        }
    }
}
