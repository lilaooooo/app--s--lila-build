import SwiftUI

/// B6 Approve the reply. German draft with translation toggle.
struct ApproveReplyScreen: View {
    let replyDraft: ReplyDraft
    let officeName: String
    @State private var showTranslation = false
    var onApprove: () -> Void = {}
    var onEdit: () -> Void = {}

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.section) {
                // Recipient
                Card {
                    HStack(spacing: 12) {
                        IconTile(systemName: "building.2")
                        VStack(alignment: .leading, spacing: 2) {
                            Text("To: \(officeName)")
                                .font(.settleBodyMedium)
                                .foregroundStyle(.ink)
                            Text("Via \(replyDraft.channel.recipientLabel)")
                                .font(.settleSecondary)
                                .foregroundStyle(.muted)
                        }
                    }
                }

                // Draft text
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(showTranslation ? "Your language" : "German (sent)")
                            .font(.settleLabel)
                            .foregroundStyle(.muted)
                        Spacer()
                        Button {
                            withAnimation { showTranslation.toggle() }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "translate")
                                Text(showTranslation ? "Show German" : "Show translation")
                            }
                            .font(.settleSecondaryMedium)
                            .foregroundStyle(.olive)
                        }
                    }

                    Text(showTranslation ? replyDraft.translatedText : replyDraft.germanText)
                        .font(.settleBody)
                        .foregroundStyle(.ink)
                        .padding(Space.cardPadding)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.card, in: .rect(cornerRadius: Radius.card))
                        .overlay {
                            RoundedRectangle(cornerRadius: Radius.card)
                                .stroke(Color.cardBorder, lineWidth: 1)
                        }
                }

                AIDisclosure(kind: .drafted)

                // Hand-off note, SPEC.md section 6.6
                FooterNote(text: replyDraft.channel.handOffNote, icon: "lock.shield")
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 100)
            .padding(.top, Space.top)
        }
        .safeAreaInset(edge: .bottom) {
            EqualWidthRow {
                SecondaryButton(title: "Edit reply", icon: "pencil") { onEdit() }
            } second: {
                PrimaryButton(title: "Approve & send", icon: "paperplane") { onApprove() }
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.vertical, 12)
            .background(Color.ground)
        }
        .background(Color.ground.ignoresSafeArea())
        .navigationTitle("Review reply")
        .navigationBarTitleDisplayMode(.inline)
    }
}
