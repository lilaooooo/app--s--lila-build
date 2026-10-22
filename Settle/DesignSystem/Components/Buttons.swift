import SwiftUI

// SPEC.md section 10. Radius 12, minimum 44 pt tall.

struct PrimaryButton: View {
    let title: String
    var icon: String?
    var tint: Color = .olive
    var textColor: Color = .card
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon { Image(systemName: icon) }
                Text(title)
            }
            .font(.settleButton)
            .foregroundStyle(textColor)
            .frame(maxWidth: .infinity, minHeight: Hit.min)
            .padding(.horizontal, 16)
            .background(tint.opacity(isEnabled ? 1 : 0.4), in: .rect(cornerRadius: Radius.button))
        }
        .disabled(!isEnabled)
        .accessibilityIdentifier(title)
    }
}

struct SecondaryButton: View {
    let title: String
    var icon: String?
    var isEnabled: Bool = true
    var subtitle: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon { Image(systemName: icon) }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.settleButton)
                    if let subtitle {
                        Text(subtitle).font(.settleSecondary).foregroundStyle(.muted)
                    }
                }
            }
            .foregroundStyle(isEnabled ? Color.ink : Color.muted)
            .frame(maxWidth: .infinity, minHeight: Hit.min)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.card, in: .rect(cornerRadius: Radius.button))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.button)
                    .stroke(Color.cardBorder, lineWidth: 1)
            }
        }
        .disabled(!isEnabled)
        .accessibilityIdentifier(title)
    }
}

/// Plain text button, as "Skip" on A2 or "Something looks wrong?" on B4.
struct TextButton: View {
    let title: String
    var color: Color = .olive
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.settleSecondaryMedium)
                .foregroundStyle(color)
                .frame(minHeight: Hit.min)
        }
    }
}
