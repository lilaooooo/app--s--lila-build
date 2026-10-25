import SwiftUI

/// Card surface, SPEC.md section 10. Radius 20, 1 pt border.
struct Card<Content: View>: View {
    var fill: Color = .card
    var border: Color = .cardBorder
    var padding: CGFloat = Space.cardPadding
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(fill, in: .rect(cornerRadius: Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.card)
                    .stroke(border, lineWidth: 1)
            }
    }
}

struct SectionHeader: View {
    let title: String
    var action: (title: String, handler: () -> Void)?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title.uppercased())
                .font(.settleLabel)
                .tracking(0.6)
                .foregroundStyle(.muted)
            Spacer()
            if let action {
                Button(action.title, action: action.handler)
                    .font(.settleSecondaryMedium)
                    .foregroundStyle(.olive)
            }
        }
        .accessibilityAddTraits(.isHeader)
    }
}

/// Icon in a rounded tile, used on A3, C1 and C3.
struct IconTile: View {
    let systemName: String
    var fill: Color = .chipFill
    var color: Color = .ink
    var size: CGFloat = 40

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: size * 0.44, weight: .medium))
            .foregroundStyle(color)
            .frame(width: size, height: size)
            .background(fill, in: .rect(cornerRadius: size * 0.3))
            .accessibilityHidden(true)
    }
}

/// Encouraging line under a large screen title.
struct ScreenSubtitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.settleBody)
            .foregroundStyle(.muted)
            .readable()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, -12)
            .padding(.bottom, -14)
    }
}
