import Foundation

// SPEC.md section 7: MockAnalysisService returns fixtures after a 1.5s delay.

struct MockAnalysisService: AnalysisService {

    func analyze(_ request: AnalysisRequest) async throws -> LetterAnalysis {
        try await Task.sleep(for: .seconds(1.5))

        // Match fixture by known office keywords in the OCR text
        let text = request.text.lowercased()

        if text.contains("beitragsservice") || text.contains("rundfunkbeitrag") {
            return SampleData.broadcastingFeeAnalysis
        }

        if text.contains("steuerliche identifikationsnummer") || text.contains("bundeszentralamt") {
            return SampleData.taxIDAnalysis
        }

        // Low confidence fallback for unrecognized text
        if request.ocrConfidence < LetterAnalysis.confidenceFloor {
            return LetterAnalysis(
                office: "Unknown",
                officeType: .other,
                risk: .actionNeeded,
                headline: "",
                summary: "",
                steps: [],
                deadlines: [],
                replyOptions: [],
                sources: [],
                confidence: request.ocrConfidence,
                requiresHumanCheck: true,
                isLikelyScam: false
            )
        }

        // Default: broadcasting fee fixture
        return SampleData.broadcastingFeeAnalysis
    }
}
