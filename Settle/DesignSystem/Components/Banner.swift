import SwiftUI

/// Notification banner: icon badge, title, message and an optional tap action.
/// One shape for every "heads up" on a screen, tinted by kind.
struct Banner: View {
    enum Kind {
        case action, warning, success, info

        var tint: Color {
            switch self {
            case .action: .actionTint
            case .warning: .warnTint
            case .success: .okTint
            case .info: .chipFill
            }
        }
        var strong: Color {
            switch self {
            case .action: .action
            case .warning: .warnText
            case .success: .okText
            case .info: .muted
            }
        }
        var text: Color {
            switch self {
            case .action: .actionText
            case .warning: .warnText
            case .success: .okText
            case .info: .ink
            }
        }
        var icon: String {
            switch self {
            case .action: "exclamationmark"
            case .warning: "exclamationmark.triangle.fill"
            case .success: "checkmark"
            case .info: "info"
            }
        }
    }

    let kind: Kind
    let title: String
    var message: String?
    var detail: String?
    var action: (() -> Void)?

    var body: some View {
        let content = HStack(alignment: .top, spacing: 14) {
            Image(systemName: kind.icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(kind == .action ? Color.card : kind.strong)
                .frame(width: 32, height: 32)
                .background(kind == .action ? kind.strong : Color.card.opacity(0.7), in: .circle)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.settleTitle)
                    .foregroundStyle(Color.ink)
                if let message {
                    Text(message)
                        .font(.settleBody)
                        .foregroundStyle(Color.ink.opacity(0.8))
                        .readable()
                }
                if let detail {
                    Text(detail)
                        .font(.settleSecondaryMedium)
                        .foregroundStyle(kind.text)
                        .padding(.top, 2)
                }
            }
            Spacer(minLength: 0)
            if action != nil {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(kind.text.opacity(0.7))
                    .padding(.top, 8)
            }
        }
        .padding(Space.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(kind.tint, in: .rect(cornerRadius: Radius.card))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.card)
                .stroke(kind.strong.opacity(0.25), lineWidth: 1)
        }

        if let action {
            Button(action: action) { content }.buttonStyle(.plain)
        } else {
            content.accessibilityElement(children: .combine)
        }
    }
}
