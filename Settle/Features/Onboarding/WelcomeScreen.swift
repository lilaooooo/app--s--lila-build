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

                Illustration(name: "illWel", height: 270)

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
                    PrimaryButton(title: "Get started", tint: .card, textColor: .ink) {
                        onGetStarted()
                    }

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
