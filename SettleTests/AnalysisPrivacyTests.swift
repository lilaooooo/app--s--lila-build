import XCTest
@testable import Settle

/// P3: Only redacted text goes to the analysis endpoint. Never images or PDFs.
/// These tests verify the AnalysisRequest contract and the MockAnalysisService.
final class AnalysisPrivacyTests: XCTestCase {

    /// P3: AnalysisRequest carries only a text field — no image/PDF data path exists.
    func testAnalysisRequestHasNoImageField() {
        let mirror = Mirror(reflecting: AnalysisRequest(
            requestId: "test",
            text: "[NAME_1] owes [IBAN_1]",
            ocrConfidence: 0.9,
            explanationLanguage: "en",
            context: .init(city: "Berlin", situations: [], knownOffices: [])
        ))
        let labels = mirror.children.compactMap(\.label)
        // The struct must have no field that could carry binary data.
        for label in labels {
            XCTAssertFalse(
                label.lowercased().contains("image") || label.lowercased().contains("pdf") || label.lowercased().contains("file"),
                "AnalysisRequest must not have a field named '\(label)' — only redacted text may be sent (P3)"
            )
        }
    }

    /// P3: Text sent to analysis must be redacted — no raw PII.
    func testRedactedTextSentToAnalysis() {
        let ocrText = "Frau Ana Souza, IBAN DE89 3704 0044 0532 0130 00, Steuer-ID 12345678901"
        let redaction = Redactor.redact(ocrText)

        // The redacted text must not contain the original PII
        XCTAssertFalse(redaction.redactedText.contains("Ana Souza"))
        XCTAssertFalse(redaction.redactedText.contains("DE89"))
        XCTAssertFalse(redaction.redactedText.contains("12345678901"))

        // But the placeholders are present
        XCTAssertTrue(redaction.redactedText.contains("[NAME_"))
        XCTAssertTrue(redaction.redactedText.contains("[IBAN_"))
        XCTAssertTrue(redaction.redactedText.contains("[TAX_ID_"))
    }

    /// P3: MockAnalysisService receives only the (already redacted) text.
    func testMockServiceReceivesRedactedText() async throws {
        let service = MockAnalysisService()
        let request = AnalysisRequest(
            requestId: "test",
            text: "[NAME_1] schuldet [IBAN_1]", // Already redacted
            ocrConfidence: 0.9,
            explanationLanguage: "en",
            context: .init(city: "Berlin", situations: [], knownOffices: [])
        )
        // This should not crash or leak — the service only sees placeholders.
        let result = try await service.analyze(request)
        XCTAssertFalse(result.office.isEmpty)
    }

    /// B5: Low confidence triggers needsHumanCheck.
    func testLowConfidenceTriggersFallback() async throws {
        let service = MockAnalysisService()
        let request = AnalysisRequest(
            requestId: "test",
            text: "some unrecognizable text",
            ocrConfidence: 0.42, // Below the 0.7 floor
            explanationLanguage: "en",
            context: .init(city: "Berlin", situations: [], knownOffices: [])
        )
        let result = try await service.analyze(request)
        XCTAssertTrue(result.needsHumanCheck, "Low-confidence fixture must trigger B5 screen")
    }
}
