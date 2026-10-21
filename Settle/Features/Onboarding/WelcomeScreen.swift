import SwiftUI

/// A1 Welcome. Olive background, logo, "Every official letter, understood."
struct WelcomeScreen: View {
    var onGetStarted: () -> Void
    var onAlreadyHaveAccount: () -> Void

    var body: some View {
        ZStack {
            Color.olive.ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()
                // Logo placeholder — replace with the bundled asset in a later pass
                Image(systemName: "envelope.open")
                    .font(.system(size: 52))
                    .foregroundStyle(.card)
                    .accessibilityHidden(true)

                SerifHeadline(
                    text: "Every official letter, ",
                    emphasis: "understood.",
                    size: 42,
                    color: .card
                )
                .multilineTextAlignment(.center)
                .padding(.horizontal, Space.screenEdge)

                Spacer()

                VStack(spacing: 12) {
                    PrimaryButton(title: "Get started", tint: .card) {
                        onGetStarted()
                    }
                    .tint(.ink)

                    #if DEBUG
                    TextButton(title: "I already have an account", color: .card) {
                        onAlreadyHaveAccount()
                    }
                    #endif
                }
                .padding(.horizontal, Space.screenEdge)
                .padding(.bottom, 16)
            }
        }
    }
}
