import SwiftUI

/// A6 Reminders.
struct RemindersScreen: View {
    @Binding var pushEnabled: Bool
    @Binding var emailEnabled: Bool
    @Binding var calendarEnabled: Bool
    var onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.section) {
                SerifHeadline(text: "Never miss a\ndeadline")
                    .padding(.top, 8)

                // Sample reminder preview
                Card {
                    HStack(spacing: 12) {
                        Image(systemName: "bell.fill")
                            .foregroundStyle(.olive)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("2 days left to reply to the Beitragsservice")
                                .font(.settleBodyMedium)
                                .foregroundStyle(.ink)
                            Text("Your reply is drafted. Tap to review and approve.")
                                .font(.settleSecondary)
                                .foregroundStyle(.muted)
                        }
                    }
                }

                VStack(spacing: 0) {
                    Toggle("Push notifications", isOn: $pushEnabled)
                        .font(.settleBody)
                        .tint(.olive)
                        .padding(.vertical, 12)
                    RowDivider()
                    Toggle("Email reminders", isOn: $emailEnabled)
                        .font(.settleBody)
                        .tint(.olive)
                        .padding(.vertical, 12)
                    RowDivider()
                    Toggle("Calendar events", isOn: $calendarEnabled)
                        .font(.settleBody)
                        .tint(.olive)
                        .padding(.vertical, 12)
                }
                .foregroundStyle(.ink)
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 100)
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Turn on reminders") { onContinue() }
                .padding(.horizontal, Space.screenEdge)
                .padding(.vertical, 12)
                .background(.ultraThinMaterial)
        }
        .background(Color.ground.ignoresSafeArea())
    }
}
