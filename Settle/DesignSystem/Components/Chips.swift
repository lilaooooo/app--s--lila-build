import SwiftUI

/// Fully rounded chip. Selectable form is used for situations (A5) and document types (C4).
struct Chip: View {
    let title: String
    var icon: String?
    var isSelected: Bool = false
    var action: (() -> Void)?

    var body: some View {
        if let action {
            Button(action: action) { label }
                .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
                .accessibilityIdentifier("chip-\(title)")
        } else {
            label
        }
    }

    private var label: some View {
        HStack(spacing: 6) {
            if let icon { Image(systemName: icon).font(.system(size: 12, weight: .medium)) }
            Text(title)
                .font(.settleSecondaryMedium)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
        .foregroundStyle(isSelected ? Color.card : Color.ink)
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(isSelected ? Color.olive : Color.chipFill, in: .capsule)
    }
}

/// Status chip with a token pair, SPEC.md section 10.
struct StatusChip: View {
    enum Kind {
        case info, actionNeeded, urgent, ready, missing, warning, stored

        var tint: Color {
            switch self {
            case .info: .chipFill
            case .actionNeeded, .urgent: .actionTint
            case .ready, .stored: .okTint
            case .missing: .actionTint
            case .warning: .warnTint
            }
        }

        var text: Color {
            switch self {
            case .info: .muted
            case .actionNeeded, .urgent, .missing: .actionText
            case .ready, .stored: .okText
            case .warning: .warnText
            }
        }

        var icon: String? {
            switch self {
            case .info: "info.circle.fill"
            case .actionNeeded: "exclamationmark.circle.fill"
            case .urgent: "exclamationmark.triangle.fill"
            case .ready: "checkmark.circle.fill"
            case .missing: "circle.dashed"
            case .warning: "exclamationmark.triangle.fill"
            case .stored: "lock.fill"
            }
        }
    }

    let title: String
    let kind: Kind

    var body: some View {
        HStack(spacing: 5) {
            if let icon = kind.icon {
                Image(systemName: icon).font(.system(size: 11, weight: .semibold))
            }
            Text(title)
                .font(.settleSecondaryMedium)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
        .foregroundStyle(kind.text)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(kind.tint, in: .capsule)
    }
}

/// "On this iPhone · encrypted", C1. Also the A5 and C3 footers.
struct StoredOnDeviceBadge: View {
    var text: String = "On this iPhone · encrypted"

    var body: some View {
        StatusChip(title: text, kind: .stored)
    }
}

struct FooterNote: View {
    let text: String
    var icon: String = "iphone"

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 14))
            Text(text).font(.settleSecondary).readable()
        }
        .foregroundStyle(.muted)
        .frame(maxWidth: .infinity, alignment: .center)
        .multilineTextAlignment(.center)
    }
}

/// SPEC.md P10. Every AI-written screen carries one of these.
struct AIDisclosure: View {
    enum Kind: String {
        case explained = "Explained by AI"
        case drafted = "Drafted by AI"
    }

    let kind: Kind

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "sparkles").font(.system(size: 11))
            Text(kind.rawValue).font(.settleSecondary)
        }
        .foregroundStyle(.muted)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Color.chipFill.opacity(0.7), in: .capsule)
        .accessibilityLabel(kind.rawValue)
    }
}
