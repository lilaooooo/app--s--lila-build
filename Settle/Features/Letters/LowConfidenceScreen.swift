import SwiftUI

/// B5 Low confidence. SPEC.md: no explanation, deadline or reply shown as fact.
struct LowConfidenceScreen: View {
    let letter: Letter
    var onRetakePhoto: () -> Void = {}
    var onAskOffice: () -> Void = {}

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.section) {
                Card(fill: .warnTint, border: .warnText.opacity(0.3)) {
                    VStack(alignment: .leading, spacing: 8) {
                        StatusChip(title: "Low confidence", kind: .warning)
                        Text("Settle couldn't read this letter well enough to give a reliable explanation.")
                            .font(.settleBody)
                            .foregroundStyle(.ink)
                    }
                }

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
                    SecondaryButton(title: "Ask the office", subtitle: "Draft a German question", icon: "envelope", action: onAskOffice)
                    SecondaryButton(title: "Ask an adviser", subtitle: "Coming soon", icon: "person.2", isEnabled: false) {}
                }
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 40)
        }
        .background(Color.ground.ignoresSafeArea())
        .navigationTitle("Letter")
    }
}
