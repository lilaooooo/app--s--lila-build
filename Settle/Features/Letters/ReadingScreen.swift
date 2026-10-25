import SwiftUI

/// B3 Reading. Shows progress steps while the analysis runs.
/// Phase 4: driven by LetterFlowViewModel.state.
struct ReadingScreen: View {
    @Bindable var viewModel: LetterFlowViewModel
    var onCancel: () -> Void
    var onDone: (UUID, Bool) -> Void // (letterID, lowConfidence)

    private var currentStep: Int {
        if case .reading(let step) = viewModel.state { return step }
        return 0
    }

    private let steps: [ProgressSteps.Step] = [
        .init(title: "Text read"),
        .init(title: "Sender found"),
        .init(title: "Finding deadlines"),
        .init(title: "Writing your explanation"),
    ]

    var body: some View {
        VStack(spacing: Space.section) {
            Spacer()

            if case .failed(let message) = viewModel.state {
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 32))
                        .foregroundStyle(.warnText)
                    Text(message)
                        .font(.settleBody)
                        .foregroundStyle(.ink)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, Space.screenEdge)
                .transition(.opacity.combined(with: .scale(scale: 0.95)))
            } else {
                Text("Understanding your letter")
                    .font(Serif.regular(28))
                    .foregroundStyle(Color.ink)
                    .multilineTextAlignment(.center)
                ProgressSteps(steps: steps, current: currentStep)
                    .fixedSize()
                    .frame(maxWidth: .infinity)
                    .transition(.opacity)
            }

            Spacer()
            FooterNote(
                text: "Read on an EU server, deleted after.\nNever used to train AI.",
                icon: "globe.europe.africa"
            )
            .padding(.horizontal, Space.screenEdge)

            SecondaryButton(title: "Cancel") {
                viewModel.cancel()
                onCancel()
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 16)
        }
        .background(Color.ground.ignoresSafeArea())
        .navigationBarBackButtonHidden()
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.state)
        .onChange(of: viewModel.state) { _, newState in
            if case .done(let letterID, let lowConfidence) = newState {
                onDone(letterID, lowConfidence)
            }
        }
    }
}
