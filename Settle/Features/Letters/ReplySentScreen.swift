import SwiftUI

/// B7 Reply sent. Receipt with recipient, time, closed deadline.
struct ReplySentScreen: View {
    let officeName: String
    let channel: ReplyChannel
    let sentDate: Date
    let deadlineTitle: String?
    var onDone: () -> Void = {}

    var body: some View {
        VStack(spacing: Space.section) {
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 56))
                .foregroundStyle(.olive)
                .accessibilityHidden(true)
            Text("Reply sent")
                .font(Serif.regular(30))
                .foregroundStyle(.ink)

            Card {
                VStack(alignment: .leading, spacing: 10) {
                    row("To", officeName)
                    RowDivider()
                    row("Via", channel.recipientLabel)
                    RowDivider()
                    row("Sent", sentDate.formatted(date: .abbreviated, time: .shortened))
                    if let deadlineTitle {
                        RowDivider()
                        HStack {
                            Text("Deadline closed")
                                .font(.settleSecondary)
                                .foregroundStyle(.muted)
                            Spacer()
                            StatusChip(title: deadlineTitle, kind: .ready)
                        }
                    }
                }
            }
            .padding(.horizontal, Space.screenEdge)

            Text("A copy is saved in the case.")
                .font(.settleSecondary)
                .foregroundStyle(.muted)

            Spacer()
            PrimaryButton(title: "Done") { onDone() }
                .padding(.horizontal, Space.screenEdge)
                .padding(.bottom, 16)
        }
        .background(Color.ground.ignoresSafeArea())
        .navigationBarBackButtonHidden()
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.settleSecondary)
                .foregroundStyle(.muted)
            Spacer()
            Text(value)
                .font(.settleBodyMedium)
                .foregroundStyle(.ink)
        }
    }
}
