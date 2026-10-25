import SwiftUI

/// B7 Reply sent. Receipt with recipient, time, closed deadline.
struct ReplySentScreen: View {
    let officeName: String
    let channel: ReplyChannel
    let sentDate: Date
    let deadlineTitle: String?
    var onDone: () -> Void = {}
    @State private var appeared = false

    var body: some View {
        VStack(spacing: Space.section) {
            Spacer()
            Illustration(name: "illSent", height: 160)
                .scaleEffect(appeared ? 1 : 0.85)
                .opacity(appeared ? 1 : 0)
            Text("Reply sent")
                .font(Serif.regular(30))
                .foregroundStyle(.ink)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 8)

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
            .staggerIn(appeared: appeared, index: 1)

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
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                appeared = true
            }
        }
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
