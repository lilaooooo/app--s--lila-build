#if DEBUG
import SwiftUI

// Portfolio recording aid, not part of the shipping app. Replays the three animated
// moments that best show Settle's top functionality (reading a letter, explaining it,
// confirming a sent reply) on a loop against real sample data, so each can be screen
// recorded on its own without touching camera, OCR, or network.
struct ShowcaseScreen: View {
    var onDismiss: () -> Void

    var body: some View {
        NavigationStack {
            List {
                NavigationLink("Onboarding (A1 to A7)") {
                    OnboardingShowcase()
                        .navigationBarBackButtonHidden()
                }
                NavigationLink("Reminders (A6)") {
                    RemindersShowcase()
                }
                NavigationLink("Reading a letter (B3)") {
                    ReadingLoopShowcase()
                }
                NavigationLink("Explaining it (B4)") {
                    ExplanationLoopShowcase()
                }
                NavigationLink("Reply sent (B7)") {
                    ReplySentLoopShowcase()
                }
            }
            .navigationTitle("Showcase")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", action: onDismiss)
                }
            }
        }
    }
}

/// The real onboarding flow, restartable any time. Finishing it (or tapping
/// "I already have an account") returns to the Showcase without saving anything.
private struct OnboardingShowcase: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        OnboardingFlow { _ in dismiss() }
            .overlay(alignment: .bottomLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .padding(9)
                        .background(.ultraThinMaterial, in: .circle)
                }
                .padding(.leading, 8)
                .padding(.bottom, 2)
                .accessibilityLabel("Exit onboarding")
            }
    }
}

private struct RemindersShowcase: View {
    @State private var push = true
    @State private var email = false
    @State private var calendar = false

    var body: some View {
        RemindersScreen(pushEnabled: $push, emailEnabled: $email, calendarEnabled: $calendar, onContinue: {})
    }
}

/// Loops the four-step reading progress, matching ReadingScreen's real animation.
private struct ReadingLoopShowcase: View {
    @State private var currentStep = 0
    private let steps: [ProgressSteps.Step] = [
        .init(title: "Text read"),
        .init(title: "Sender found"),
        .init(title: "Finding deadlines"),
        .init(title: "Writing your explanation"),
    ]
    private let timer = Timer.publish(every: 0.9, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack {
            Spacer()
            ProgressSteps(steps: steps, current: currentStep)
                .fixedSize()
                .frame(maxWidth: .infinity)
            Spacer()
        }
        .background(Color.ground.ignoresSafeArea())
        .onReceive(timer) { _ in
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                currentStep = currentStep >= steps.count ? 0 : currentStep + 1
            }
        }
    }
}

/// Replays ExplanationScreen's staggered content cascade by recreating the real
/// screen on a loop, with the sample broadcasting-fee letter.
private struct ExplanationLoopShowcase: View {
    @State private var cycle = 0
    private let letter = SampleData.makeBroadcastingFeeLetter()
    private let timer = Timer.publish(every: 3.2, on: .main, in: .common).autoconnect()

    var body: some View {
        ExplanationScreen(letter: letter)
            .id(cycle)
            .onReceive(timer) { _ in cycle += 1 }
    }
}

/// Replays ReplySentScreen's checkmark draw and receipt slide-up on a loop.
private struct ReplySentLoopShowcase: View {
    @State private var cycle = 0
    @Environment(\.dismiss) private var dismiss
    private let letter = SampleData.makeBroadcastingFeeLetter()
    private let timer = Timer.publish(every: 2.6, on: .main, in: .common).autoconnect()

    var body: some View {
        // ReplySentScreen hides its back button by design (it's a terminal
        // confirmation screen in the real flow) — "Done" is the only way out,
        // so route it to dismiss here instead of its no-op default.
        ReplySentScreen(
            officeName: letter.office ?? "Office",
            channel: letter.replyDraft?.channel ?? .post,
            sentDate: .now,
            deadlineTitle: letter.analysis?.deadlines.first?.title,
            onDone: { dismiss() }
        )
        .id(cycle)
        .onReceive(timer) { _ in cycle += 1 }
    }
}
#endif
