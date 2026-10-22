import SwiftUI

/// A8 (first use) and B1 (Home). Tab bar is outside this view.
struct HomeScreen: View {
    let cases: [SettleCase]
    let deadlines: [Deadline]
    var onScan: () -> Void
    var onCaseSelected: (SettleCase) -> Void
    var onLetterSelected: (Letter) -> Void

    private var urgentDeadline: Deadline? {
        deadlines.filter { !$0.isClosed && $0.dueOn != nil }
            .sorted { ($0.dueOn ?? .distantFuture) < ($1.dueOn ?? .distantFuture) }
            .first
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.section) {
                // Action needed card
                if let urgent = urgentDeadline {
                    actionCard(urgent)
                }

                // Empty state: common first letters, SPEC.md A8
                if cases.isEmpty {
                    emptyState
                }

                // Cases
                if !cases.isEmpty {
                    VStack(alignment: .leading, spacing: Space.stack) {
                        SectionHeader(title: "Your cases")
                        ForEach(cases) { c in
                            Card {
                                Button { onCaseSelected(c) } label: {
                                    HStack(spacing: 12) {
                                        IconTile(systemName: c.kind.icon)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(c.title)
                                                .font(.settleBodyMedium)
                                                .foregroundStyle(.ink)
                                            if let office = c.office {
                                                Text(office)
                                                    .font(.settleSecondary)
                                                    .foregroundStyle(.muted)
                                            }
                                        }
                                        Spacer()
                                        if !c.missingDocuments.isEmpty {
                                            StatusChip(title: "\(c.missingDocuments.count) missing", kind: .missing)
                                        }
                                        Image(systemName: "chevron.right")
                                            .foregroundStyle(.muted)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 100)
        }
        .safeAreaInset(edge: .bottom, alignment: .center) {
            PrimaryButton(title: "Scan a letter", icon: "camera.viewfinder") { onScan() }
                .padding(.horizontal, Space.screenEdge)
                .padding(.vertical, 12)
                .background(.ultraThinMaterial)
        }
        .background(Color.ground.ignoresSafeArea())
        .navigationTitle("Home")
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Action needed card

    private func actionCard(_ deadline: Deadline) -> some View {
        Card(fill: .actionTint, border: .action.opacity(0.3)) {
            VStack(alignment: .leading, spacing: 8) {
                StatusChip(title: "Action needed", kind: .actionNeeded)
                Text(deadline.title)
                    .font(.settleBodyMedium)
                    .foregroundStyle(.ink)
                if let days = deadline.daysLeft {
                    Text("\(days) days left")
                        .font(.settleSecondary)
                        .foregroundStyle(.actionText)
                }
            }
        }
    }

    // MARK: - Empty state (A8)

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: Space.stack) {
            Text("Letters newcomers get first")
                .font(.settleBodyMedium)
                .foregroundStyle(.muted)

            ForEach(SampleData.commonFirstLetters, id: \.office) { item in
                Card {
                    HStack(spacing: 12) {
                        Image(systemName: "envelope")
                            .foregroundStyle(.muted)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.office)
                                .font(.settleBodyMedium)
                                .foregroundStyle(.ink)
                            Text(item.about)
                                .font(.settleSecondary)
                                .foregroundStyle(.muted)
                        }
                        Spacer()
                    }
                }
            }
        }
    }
}
