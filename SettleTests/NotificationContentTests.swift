import XCTest
@testable import Settle

/// P7: Lock-screen notifications show office and date only, or nothing.
/// Never letter content, amounts or numbers.
final class NotificationContentTests: XCTestCase {

    // MARK: - officeAndDate mode

    func testOfficeAndDateShowsOfficeName() {
        let content = ReminderService.buildContent(
            office: "Beitragsservice",
            daysLabel: "2 days left",
            dueDate: Date.now,
            lockScreenDetail: .officeAndDate
        )
        XCTAssertTrue(content.title.contains("Beitragsservice"))
        XCTAssertTrue(content.title.contains("2 days left"))
    }

    func testOfficeAndDateBodyIsGeneric() {
        let content = ReminderService.buildContent(
            office: "Finanzamt",
            daysLabel: "7 days left",
            dueDate: Date.now,
            lockScreenDetail: .officeAndDate
        )
        // Body must be a generic prompt, never letter content or amounts
        XCTAssertFalse(content.body.contains("€"))
        XCTAssertFalse(content.body.contains("EUR"))
        XCTAssertEqual(content.body, "Your reply is drafted. Tap to review and approve.")
    }

    // MARK: - hidden mode

    func testHiddenShowsNoOffice() {
        let content = ReminderService.buildContent(
            office: "Beitragsservice",
            daysLabel: "2 days left",
            dueDate: Date.now,
            lockScreenDetail: .hidden
        )
        XCTAssertFalse(content.title.contains("Beitragsservice"))
        XCTAssertFalse(content.title.contains("2 days"))
    }

    func testHiddenBodyIsEmpty() {
        let content = ReminderService.buildContent(
            office: "Finanzamt",
            daysLabel: "Today",
            dueDate: Date.now,
            lockScreenDetail: .hidden
        )
        XCTAssertTrue(content.body.isEmpty)
    }

    func testHiddenTitleIsGeneric() {
        let content = ReminderService.buildContent(
            office: "Ausländerbehörde",
            daysLabel: "Today",
            dueDate: Date.now,
            lockScreenDetail: .hidden
        )
        XCTAssertEqual(content.title, "Deadline reminder")
    }
}
