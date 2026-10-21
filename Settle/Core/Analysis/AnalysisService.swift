import Foundation

// SPEC.md section 7. The app talks to one endpoint through this protocol.

/// Request sent to the analysis endpoint.
struct AnalysisRequest: Codable {
    var requestId: String
    var text: String  // redacted OCR text, SPEC.md P3/P4
    var ocrConfidence: Double
    var explanationLanguage: String
    var context: AnalysisContext

    struct AnalysisContext: Codable {
        var city: String
        var situations: [String]
        var knownOffices: [String]
    }
}

/// Protocol for the analysis service. Implementations:
/// - MockAnalysisService: returns fixtures after 1.5s delay (phases 1–3)
/// - RemoteAnalysisService: calls the real endpoint (phase 4+, behind debug switch)
protocol AnalysisService: Sendable {
    func analyze(_ request: AnalysisRequest) async throws -> LetterAnalysis
}

enum AnalysisError: Error, LocalizedError {
    case timeout
    case serverError(statusCode: Int)
    case decodingFailed
    case cancelled

    var errorDescription: String? {
        switch self {
        case .timeout: "The server took too long to respond. Please try again."
        case .serverError(let code): "Server error (\(code)). Please try again."
        case .decodingFailed: "Could not read the server response."
        case .cancelled: "Analysis was cancelled."
        }
    }
}
