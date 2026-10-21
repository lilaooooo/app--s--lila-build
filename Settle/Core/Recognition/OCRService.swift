import Vision
import UIKit
import os

// SPEC.md section 3: Vision VNRecognizeTextRequest, languages de-DE + en-US, accurate mode.
// All OCR runs fully on the device. Never leaves the device unredacted (P3).

private let logger = Logger(subsystem: "app.settle", category: "ocr")

enum OCRService {

    /// Recognize text from an image. Returns the full recognized string.
    /// Runs on the device only — no network (P1, P3).
    static func recognizeText(in image: CGImage) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                guard let observations = request.results as? [VNRecognizedTextObservation] else {
                    continuation.resume(returning: "")
                    return
                }
                let text = observations
                    .compactMap { $0.topCandidates(1).first?.string }
                    .joined(separator: "\n")
                continuation.resume(returning: text)
            }

            request.recognitionLevel = .accurate
            request.recognitionLanguages = ["de-DE", "en-US"]
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(cgImage: image, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }

    /// Recognize text from all pages of a scanned document.
    /// Returns (combined text, per-page confidence average).
    static func recognizePages(_ images: [CGImage]) async throws -> (text: String, confidence: Double) {
        var allText: [String] = []
        var totalConfidence: Double = 0

        for image in images {
            let (text, confidence) = try await recognizeWithConfidence(image)
            allText.append(text)
            totalConfidence += confidence
        }

        let combined = allText.joined(separator: "\n\n---\n\n")
        let avgConfidence = images.isEmpty ? 0 : totalConfidence / Double(images.count)
        return (combined, avgConfidence)
    }

    /// Single-page recognition that also reports confidence.
    private static func recognizeWithConfidence(_ image: CGImage) async throws -> (String, Double) {
        try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                guard let observations = request.results as? [VNRecognizedTextObservation] else {
                    continuation.resume(returning: ("", 0))
                    return
                }
                let lines = observations.compactMap { $0.topCandidates(1).first }
                let text = lines.map(\.string).joined(separator: "\n")
                let avgConf = lines.isEmpty ? 0 : lines.map(\.confidence).reduce(0, +) / Float(lines.count)
                continuation.resume(returning: (text, Double(avgConf)))
            }

            request.recognitionLevel = .accurate
            request.recognitionLanguages = ["de-DE", "en-US"]
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(cgImage: image, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}
