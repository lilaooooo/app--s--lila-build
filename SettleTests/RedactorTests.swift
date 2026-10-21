import XCTest
@testable import Settle

/// P4: Redactor covers every PII type named in SPEC.md section 8.
final class RedactorTests: XCTestCase {

    // MARK: - IBAN

    func testRedactsGermanIBAN() {
        let text = "Bitte überweisen Sie an DE89 3704 0044 0532 0130 00 bis zum 15.11."
        let result = Redactor.redact(text)
        XCTAssertFalse(result.redactedText.contains("DE89"))
        XCTAssertTrue(result.redactedText.contains("[IBAN_1]"))
        XCTAssertEqual(result.replacements["[IBAN_1]"], "DE89 3704 0044 0532 0130 00")
    }

    // MARK: - Tax ID

    func testRedactsTaxID() {
        let text = "Steuerliche ID: 12345678901"
        let result = Redactor.redact(text)
        XCTAssertFalse(result.redactedText.contains("12345678901"))
        XCTAssertTrue(result.redactedText.contains("[TAX_ID_"))
    }

    // MARK: - Contribution number

    func testRedactsContributionNumber() {
        let text = "Beitragsnummer: 123456789 012 3"
        let result = Redactor.redact(text)
        XCTAssertFalse(result.redactedText.contains("123456789"))
        XCTAssertTrue(result.redactedText.contains("[CONTRIBUTION_"))
    }

    // MARK: - Case/reference number

    func testRedactsCaseNumber() {
        let text = "Az.: 12-345/67 betreffend Ihren Antrag"
        let result = Redactor.redact(text)
        XCTAssertFalse(result.redactedText.contains("12-345/67"))
        XCTAssertTrue(result.redactedText.contains("[CASE_NUMBER_"))
    }

    // MARK: - Phone

    func testRedactsPhoneNumber() {
        let text = "Rufen Sie an unter +49 30 1234567"
        let result = Redactor.redact(text)
        XCTAssertFalse(result.redactedText.contains("1234567"))
        XCTAssertTrue(result.redactedText.contains("[PHONE_"))
    }

    // MARK: - Email

    func testRedactsEmail() {
        let text = "Schreiben Sie an info@berlin.de bitte"
        let result = Redactor.redact(text)
        XCTAssertFalse(result.redactedText.contains("info@berlin.de"))
        XCTAssertTrue(result.redactedText.contains("[EMAIL_"))
    }

    // MARK: - Date of birth

    func testRedactsDateOfBirth() {
        let text = "geboren: 15.03.1990 in Berlin"
        let result = Redactor.redact(text)
        XCTAssertFalse(result.redactedText.contains("15.03.1990"))
        XCTAssertTrue(result.redactedText.contains("[DOB_"))
    }

    // MARK: - Address

    func testRedactsAddress() {
        let text = "Wohnanschrift: Friedrichstraße 42, 10117 Berlin"
        let result = Redactor.redact(text)
        XCTAssertFalse(result.redactedText.contains("Friedrichstraße 42"))
        XCTAssertTrue(result.redactedText.contains("[ADDRESS_"))
    }

    // MARK: - Name

    func testRedactsName() {
        let text = "Frau Ana Souza ist hiermit eingeladen"
        let result = Redactor.redact(text)
        XCTAssertFalse(result.redactedText.contains("Ana Souza"))
        XCTAssertTrue(result.redactedText.contains("[NAME_"))
    }

    // MARK: - Restore

    func testRestoreRoundTrip() {
        let original = "Frau Ana Souza, IBAN DE89 3704 0044 0532 0130 00"
        let redacted = Redactor.redact(original)
        let restored = Redactor.restore(redacted.redactedText, replacements: redacted.replacements)
        XCTAssertTrue(restored.contains("Ana Souza"))
        XCTAssertTrue(restored.contains("DE89 3704 0044 0532 0130 00"))
    }

    // MARK: - No PII

    func testLeavesCleanTextAlone() {
        let text = "Bitte beachten Sie die Frist von zwei Wochen."
        let result = Redactor.redact(text)
        XCTAssertEqual(result.redactedText, text)
        XCTAssertTrue(result.replacements.isEmpty)
    }
}
