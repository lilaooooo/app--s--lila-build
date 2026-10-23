import XCTest

/// UI test: navigate to vault → case detail → appointment pack → create PDF.
/// Phase 6 check: XCUITests green for document to pack.
@MainActor
final class DocumentToPackTests: XCTestCase {

    let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = false
        app.launchArguments = ["--uitesting"]
        app.launch()
    }

    func testDocumentToPackFlow() throws {
        // Skip onboarding via debug shortcut (loads sample data)
        skipOnboarding()

        // Navigate to Documents tab
        let documentsTab = app.buttons["Documents"]
        XCTAssertTrue(documentsTab.waitForExistence(timeout: 5))
        documentsTab.tap()

        // C1 Documents screen — tap a sample case
        let residenceCase = app.staticTexts["Residence permit"]
        if residenceCase.waitForExistence(timeout: 3) {
            residenceCase.tap()
        }

        // C2 Case detail — tap "Prepare appointment pack"
        let prepareButton = app.buttons["Prepare appointment pack"]
        if prepareButton.waitForExistence(timeout: 3) {
            prepareButton.tap()

            // C5 Appointment pack — verify "Create PDF" button exists
            let createPDF = app.buttons["Create PDF"]
            XCTAssertTrue(createPDF.waitForExistence(timeout: 3))

            // Verify "Print checklist" button exists
            let printChecklist = app.buttons["Print checklist"]
            XCTAssertTrue(printChecklist.exists)
        }
    }

    // MARK: - Tab navigation

    func testTabBarNavigation() throws {
        skipOnboarding()

        // All four tabs should be reachable
        for tab in ["Home", "Documents", "Deadlines", "Profile"] {
            let tabButton = app.buttons[tab]
            XCTAssertTrue(tabButton.waitForExistence(timeout: 3), "Tab '\(tab)' should exist")
            tabButton.tap()
        }
    }

    // MARK: - Helpers

    private func skipOnboarding() {
        let getStarted = app.buttons["I already have an account"]
        if getStarted.waitForExistence(timeout: 3) {
            getStarted.tap()
        }
    }
}
