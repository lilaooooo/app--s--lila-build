import SwiftUI

/// Tappable list row, used in case lists, deadline lists and settings.
struct ListRow<Trailing: View>: View {
    let title: String
    var subtitle: String?
    var icon: String?
    var iconTint: Color = .chipFill
    var action: (() -> Void)?
    @ViewBuilder var trailing: Trailing

    var body: some View {
        if let action {
            Button(action: action) { content }
                .buttonStyle(.plain)
        } else {
            content
        }
    }

    private var content: some View {
        HStack(spacing: 12) {
            if let icon { IconTile(systemName: icon, fill: iconTint) }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.settleBodyMedium)
                    .foregroundStyle(.ink)
                if let subtitle {
                    Text(subtitle)
                        .font(.settleSecondary)
                        .foregroundStyle(.muted)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            trailing
        }
        .frame(minHeight: Hit.min)
        .contentShape(.rect)
    }
}

extension ListRow where Trailing == Image {
    init(
        title: String,
        subtitle: String? = nil,
        icon: String? = nil,
        iconTint: Color = .chipFill,
        action: (() -> Void)? = nil
    ) {
        self.init(
            title: title,
            subtitle: subtitle,
            icon: icon,
            iconTint: iconTint,
            action: action,
            trailing: { Image(systemName: "chevron.right") }
        )
    }
}

/// One line of the appointment checklist, C2 and C5.
struct ChecklistRow: View {
    let title: String
    var detail: String?
    let status: RequiredDocumentStatus
    var action: (() -> Void)?

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: status.icon)
                .font(.system(size: 18))
                .foregroundStyle(status.color)
                .frame(width: 24)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.settleBodyMedium)
                    .foregroundStyle(.ink)
                if let detail {
                    Text(detail)
                        .font(.settleSecondary)
                        .foregroundStyle(.muted)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if status == .missing {
                Text("Add")
                    .font(.settleSecondaryMedium)
                    .foregroundStyle(.actionText)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.actionTint, in: .capsule)
            }
        }
        .frame(minHeight: Hit.min)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title), \(status.label)")
        .onTapGesture { action?() }
    }
}

struct RowDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.rowDivider)
            .frame(height: 1)
            .accessibilityHidden(true)
    }
}
