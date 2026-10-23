import XCTest

/// UI test: onboarding A1 → A7 → home with sample data.
/// Phase 6 check: XCUITests green for onboarding.
@MainActor
final class OnboardingFlowTests: XCTestCase {

    let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = false
        app.launchArguments = ["--uitesting"]
        app.launch()
    }

    func testOnboardingFullFlow() throws {
        // A1 Welcome
        let getStarted = app.buttons["Get started"]
        XCTAssertTrue(getStarted.waitForExistence(timeout: 5))
        getStarted.tap()

        // A2 Intro — skip
        let skip = app.buttons["Skip"]
        XCTAssertTrue(skip.waitForExistence(timeout: 3))
        skip.tap()

        // A3 Privacy — skip Face ID
        let notNow = app.buttons["Not now"]
        XCTAssertTrue(notNow.waitForExistence(timeout: 3))
        notNow.tap()

        // A4 Language — English is pre-selected, tap Continue
        let continueBtn = app.buttons["Continue"]
        XCTAssertTrue(continueBtn.waitForExistence(timeout: 3))
        continueBtn.tap()

        // A5 Situation — type city, select a chip
        let cityField = app.textFields["cityField"]
        XCTAssertTrue(cityField.waitForExistence(timeout: 3))
        cityField.tap()
        cityField.typeText("Berlin")

        let residenceChip = app.buttons["chip-Residence permit"]
        XCTAssertTrue(residenceChip.waitForExistence(timeout: 3))
        residenceChip.tap()

        let situationContinue = app.buttons["Continue"]
        XCTAssertTrue(situationContinue.isEnabled)
        situationContinue.tap()

        // A6 Reminders — continue
        let remindersBtn = app.buttons["Turn on reminders"]
        XCTAssertTrue(remindersBtn.waitForExistence(timeout: 3))
        remindersBtn.tap()

        // A7 Success — scan first letter completes onboarding
        let scanFirst = app.buttons["Scan your first letter"]
        XCTAssertTrue(scanFirst.waitForExistence(timeout: 3))
        scanFirst.tap()

        // Should now see Home (A8/B1) with sample data in DEBUG
        let scanButton = app.buttons["Scan a letter"]
        XCTAssertTrue(scanButton.waitForExistence(timeout: 5))
    }
}
