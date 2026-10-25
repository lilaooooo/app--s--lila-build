import SwiftUI
import SwiftData
import os

// Drives the B2 → B3 → B4/B5 flow.
// 1. User scans (B2) → page images saved to FileStore
// 2. OCR runs on device (B3 step 1)
// 3. Text is redacted (P3/P4)
// 4. Redacted text sent to AnalysisService (B3 steps 2–4)
// 5. Result stored in SwiftData, placeholders restored on device
// 6. Navigate to B4 (explanation) or B5 (low confidence)

private let logger = Logger(subsystem: "app.settle", category: "letterflow")

@Observable
final class LetterFlowViewModel {

    enum State: Equatable {
        case idle
        case scanning
        case reading(step: Int) // 0-3 matching B3 progress steps
        case done(letterID: UUID, lowConfidence: Bool)
        case failed(message: String)
    }

    var state: State = .idle

    private let analysisService: any AnalysisService
    private var currentTask: Task<Void, Never>?

    /// Redaction map kept in memory for restoring placeholders in reply drafts.
    private(set) var redactionReplacements: [String: String] = [:]

    init(analysisService: any AnalysisService = MockAnalysisService()) {
        self.analysisService = analysisService
    }

    /// Start the full flow after scanning completes.
    @MainActor
    func processScannedPages(
        _ pageFiles: [String],
        ocrText: String,
        ocrConfidence: Double,
        profile: UserProfile,
        context: ModelContext
    ) {
        state = .reading(step: 0)

        currentTask = Task {
            do {
                // Step 0: Text read (already done by ScanScreen)
                try await Task.sleep(for: .milliseconds(300))
                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                    state = .reading(step: 1)
                }

                // Step 1: Sender found (part of analysis)
                // Step 2: Finding deadlines
                // Step 3: Writing explanation

                // Redact the OCR text (P3/P4)
                let redaction = Redactor.redact(ocrText)
                self.redactionReplacements = redaction.replacements

                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                    state = .reading(step: 2)
                }

                // Build the analysis request
                let request = AnalysisRequest(
                    requestId: UUID().uuidString,
                    text: redaction.redactedText, // Only redacted text leaves device (P3)
                    ocrConfidence: ocrConfidence,
                    explanationLanguage: profile.explanationLanguage,
                    context: .init(
                        city: profile.city,
                        situations: profile.situations.map(\.rawValue),
                        knownOffices: [] // ponytail: populate from existing cases when needed
                    )
                )

                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                    state = .reading(step: 3)
                }

                // Call analysis service
                let analysis = try await analysisService.analyze(request)

                // Create the letter in SwiftData
                let letter = Letter(
                    receivedOn: .now,
                    pageFiles: pageFiles,
                    recognizedText: ocrText, // Full unredacted text stays on device (P1)
                    office: analysis.office,
                    analysis: analysis,
                    status: analysis.needsHumanCheck ? .new : .needsAction
                )

                // Restore placeholders in reply options and store as draft
                if let firstOption = analysis.replyOptions.first {
                    letter.replyDraft = ReplyDraft(
                        germanText: Redactor.restore(firstOption.germanText, replacements: redaction.replacements),
                        translatedText: Redactor.restore(firstOption.translatedText, replacements: redaction.replacements),
                        channel: firstOption.channel
                    )
                }

                context.insert(letter)
                try context.save()

                state = .done(
                    letterID: letter.id,
                    lowConfidence: analysis.needsHumanCheck
                )

            } catch is CancellationError {
                state = .idle
            } catch {
                logger.error("Analysis failed: \(error.localizedDescription, privacy: .public)")
                state = .failed(message: error.localizedDescription)
            }
        }
    }

    func cancel() {
        currentTask?.cancel()
        currentTask = nil
        state = .idle
    }
}
