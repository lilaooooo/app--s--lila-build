import Foundation
import os

// SPEC.md section 7: RemoteAnalysisService calls the real endpoint.
// Behind a debug switch — only used when explicitly enabled.
// Timeout 20s, one retry. On failure, caller shows B5.

private let logger = Logger(subsystem: "app.settle", category: "analysis-remote")

struct RemoteAnalysisService: AnalysisService {

    let baseURL: URL
    let timeout: TimeInterval = 20

    init(baseURL: URL = URL(string: "https://api.settle.example/v1")!) {
        self.baseURL = baseURL
    }

    func analyze(_ request: AnalysisRequest) async throws -> LetterAnalysis {
        let url = baseURL.appendingPathComponent("analyze")
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.timeoutInterval = timeout

        let encoder = JSONEncoder()
        urlRequest.httpBody = try encoder.encode(request)

        // First attempt
        do {
            return try await perform(urlRequest)
        } catch {
            logger.warning("First attempt failed: \(error.localizedDescription, privacy: .public)")
        }

        // One retry, SPEC.md section 7
        return try await perform(urlRequest)
    }

    private func perform(_ request: URLRequest) async throws -> LetterAnalysis {
        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw AnalysisError.serverError(statusCode: 0)
        }

        guard (200..<300).contains(http.statusCode) else {
            throw AnalysisError.serverError(statusCode: http.statusCode)
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        do {
            return try decoder.decode(LetterAnalysis.self, from: data)
        } catch {
            logger.error("Decoding failed: \(error.localizedDescription, privacy: .public)")
            throw AnalysisError.decodingFailed
        }
    }
}
