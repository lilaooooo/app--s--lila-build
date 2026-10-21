import SwiftUI

/// B3 Reading. Shows progress steps while the analysis runs.
struct ReadingScreen: View {
    let letterID: UUID
    /// Driven by the view model in phase 4. Phase 1: static preview at step 2.
    var currentStep: Int = 2
    var onCancel: () -> Void
    var onDone: (UUID) -> Void

    private let steps: [ProgressSteps.Step] = [
        .init(title: "Text read"),
        .init(title: "Sender found"),
        .init(title: "Finding deadlines"),
        .init(title: "Writing your explanation"),
    ]

    var body: some View {
        VStack(spacing: Space.section) {
            Spacer()
            ProgressSteps(steps: steps, current: currentStep)
                .padding(.horizontal, Space.screenEdge)
            Spacer()
            FooterNote(
                text: "Read on an EU server, deleted after.\nNever used to train AI.",
                icon: "globe.europe.africa"
            )
            .padding(.horizontal, Space.screenEdge)

            HStack(spacing: 16) {
                SecondaryButton(title: "Cancel") { onCancel() }
                #if DEBUG
                PrimaryButton(title: "Skip to result") { onDone(letterID) }
                #endif
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 16)
        }
        .background(Color.ground.ignoresSafeArea())
        .navigationBarBackButtonHidden()
    }
}
