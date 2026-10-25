import SwiftUI

/// A5 Situation. City, arrival month, multi-select chips.
struct SituationScreen: View {
    @Binding var name: String
    @Binding var city: String
    @Binding var arrivalMonth: Date
    @Binding var situations: [Situation]
    var onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.section) {
                SerifHeadline(text: "Tell us about your\nsituation")
                    .padding(.top, 8)

                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Your first name").font(.settleLabel).foregroundStyle(.muted)
                        TextField("e.g. Liliia", text: $name)
                            .font(.settleBody)
                            .textContentType(.givenName)
                            .accessibilityIdentifier("nameField")
                            .padding(14)
                            .background(Color.card, in: .rect(cornerRadius: Radius.button))
                            .overlay {
                                RoundedRectangle(cornerRadius: Radius.button)
                                    .stroke(Color.cardBorder, lineWidth: 1)
                            }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("City").font(.settleLabel).foregroundStyle(.muted)
                        TextField("e.g. Berlin", text: $city)
                            .font(.settleBody)
                            .accessibilityIdentifier("cityField")
                            .padding(14)
                            .background(Color.card, in: .rect(cornerRadius: Radius.button))
                            .overlay {
                                RoundedRectangle(cornerRadius: Radius.button)
                                    .stroke(Color.cardBorder, lineWidth: 1)
                            }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Arrived in Germany").font(.settleLabel).foregroundStyle(.muted)
                        DatePicker("", selection: $arrivalMonth, displayedComponents: .date)
                            .datePickerStyle(.compact)
                            .labelsHidden()
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("What applies to you?").font(.settleLabel).foregroundStyle(.muted)

                    FlowLayout(spacing: 8) {
                        ForEach(Situation.allCases) { situation in
                            Chip(
                                title: situation.label,
                                isSelected: situations.contains(situation)
                            ) {
                                if let idx = situations.firstIndex(of: situation) {
                                    situations.remove(at: idx)
                                } else {
                                    situations.append(situation)
                                }
                            }
                        }
                    }
                }

                FooterNote(text: "Stored only on this iPhone")
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 100)
            .padding(.top, Space.top)
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Continue", isEnabled: !city.isEmpty && !situations.isEmpty) {
                onContinue()
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.vertical, 12)
            .background(Color.ground)
        }
        .background(Color.ground.ignoresSafeArea())
    }
}

/// Simple wrapping flow layout for chips.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        layout(in: proposal.width ?? 0, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(in: bounds.width, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private struct LayoutResult {
        var positions: [CGPoint]
        var size: CGSize
    }

    private func layout(in maxWidth: CGFloat, subviews: Subviews) -> LayoutResult {
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxX: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            maxX = max(maxX, x - spacing)
        }

        return LayoutResult(positions: positions, size: CGSize(width: maxX, height: y + rowHeight))
    }
}
