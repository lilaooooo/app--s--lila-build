import SwiftUI

/// The four reading steps on B3, SPEC.md section 6 group 2.
struct ProgressSteps: View {
    struct Step: Identifiable {
        let id = UUID()
        let title: String
    }

    let steps: [Step]
    /// Index of the step in progress. Earlier steps read as done, later ones as waiting.
    let current: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                HStack(spacing: 12) {
                    marker(for: index)
                    Text(step.title)
                        .font(index == current ? .settleBodyMedium : .settleBody)
                        .foregroundStyle(index <= current ? Color.ink : Color.muted)
                        .contentTransition(.interpolate)
                    Spacer(minLength: 0)
                }
                .animation(.spring(response: 0.35, dampingFraction: 0.7), value: current)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(step.title), \(state(for: index))")
            }
        }
    }

    @ViewBuilder
    private func marker(for index: Int) -> some View {
        if index < current {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 20))
                .foregroundStyle(.olive)
                .transition(.scale.combined(with: .opacity))
        } else if index == current {
            ProgressView()
                .controlSize(.small)
                .frame(width: 20, height: 20)
                .transition(.opacity)
        } else {
            Image(systemName: "circle")
                .font(.system(size: 20))
                .foregroundStyle(.cardBorder)
        }
    }

    private func state(for index: Int) -> String {
        if index < current { "done" } else if index == current { "in progress" } else { "waiting" }
    }
}

/// "4 of 5 ready" bar on C2.
struct ReadinessBar: View {
    let ready: Int
    let total: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("\(ready) of \(total) ready")
                .font(.settleSecondaryMedium)
                .foregroundStyle(.muted)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.chipFill)
                    Capsule()
                        .fill(Color.olive)
                        .frame(width: geo.size.width * fraction)
                }
            }
            .frame(height: 6)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(ready) of \(total) documents ready")
    }

    private var fraction: CGFloat {
        guard total > 0 else { return 0 }
        return CGFloat(ready) / CGFloat(total)
    }
}
