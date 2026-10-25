import SwiftUI

/// Lets people track a letter themselves, without drafting a reply with AI.
struct StatusPicker: View {
    let status: LetterStatus
    var onSet: (LetterStatus) -> Void

    private static let options: [(LetterStatus, String)] = [
        (.needsAction, "Needs action"),
        (.waiting, "Waiting for the office"),
        (.done, "Done"),
    ]

    private var kind: StatusChip.Kind {
        switch status {
        case .done: .ready
        case .waiting: .info
        default: .actionNeeded
        }
    }

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text("Handling this yourself?")
                    .font(.settleBodyMedium)
                    .foregroundStyle(.ink)
                Text("You don't have to use AI replies. Set the status yourself and Settle keeps track.")
                    .font(.settleSecondary)
                    .foregroundStyle(.muted)
                    .readable()
                Menu {
                    ForEach(Self.options, id: \.0) { option in
                        Button(option.1) { onSet(option.0) }
                    }
                } label: {
                    HStack {
                        StatusChip(title: status.label, kind: kind)
                        Spacer()
                        Text("Change").font(.settleSecondaryMedium).foregroundStyle(.olive)
                        Image(systemName: "chevron.up.chevron.down").font(.system(size: 11, weight: .semibold)).foregroundStyle(.olive)
                    }
                }
            }
        }
    }
}
