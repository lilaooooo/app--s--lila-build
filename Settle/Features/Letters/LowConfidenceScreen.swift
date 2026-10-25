import SwiftUI

/// B5 Low confidence. SPEC.md: no explanation, deadline or reply shown as fact.
struct LowConfidenceScreen: View {
    let letter: Letter
    var onRetakePhoto: () -> Void = {}
    var onAskOffice: () -> Void = {}

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.section) {
                Illustration(name: "illLowConf", height: 180)
                    .frame(maxWidth: .infinity)

                Banner(
                    kind: .warning,
                    title: "Low confidence",
                    message: "Settle couldn't read this letter well enough to give a reliable explanation."
                )

                // What Settle could read
                VStack(alignment: .leading, spacing: 8) {
                    Text("What Settle could read")
                        .font(.settleLabel)
                        .foregroundStyle(.muted)
                    Text(letter.recognizedText.isEmpty ? "No text could be recognized." : letter.recognizedText)
                        .font(.settleBody)
                        .foregroundStyle(.muted)
                        .padding(Space.cardPadding)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.card, in: .rect(cornerRadius: Radius.card))
                }

                VStack(spacing: 12) {
                    SecondaryButton(title: "Retake photo", icon: "camera", action: onRetakePhoto)
                    SecondaryButton(title: "Ask the office", icon: "envelope", subtitle: "Draft a German question", action: onAskOffice)
                    SecondaryButton(title: "Ask an adviser", icon: "person.2", isEnabled: false, subtitle: "Coming soon") {}
                }
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 40)
            .padding(.top, Space.top)
        }
        .background(Color.ground.ignoresSafeArea())
        .navigationTitle("Letter")
    }
}
