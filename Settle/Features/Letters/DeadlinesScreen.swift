import SwiftUI

/// B8 Deadlines. Upcoming deadlines with honest placeholders.
struct DeadlinesScreen: View {
    let deadlines: [Deadline]
    var onAddToCalendar: () -> Void = {}

    private var open: [Deadline] { deadlines.filter { !$0.isClosed }.sorted { ($0.dueOn ?? .distantFuture) < ($1.dueOn ?? .distantFuture) } }
    private var closed: [Deadline] { deadlines.filter(\.isClosed) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.section) {
                if !open.isEmpty {
                    VStack(alignment: .leading, spacing: Space.stack) {
                        SectionHeader(title: "Upcoming", action: (title: "Add to calendar", handler: onAddToCalendar))
                        ForEach(open) { d in deadlineRow(d) }
                    }
                }

                if !closed.isEmpty {
                    VStack(alignment: .leading, spacing: Space.stack) {
                        SectionHeader(title: "Done")
                        ForEach(closed) { d in deadlineRow(d) }
                    }
                }

                if deadlines.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "calendar")
                            .font(.system(size: 40, weight: .light))
                            .foregroundStyle(.muted)
                            .accessibilityHidden(true)
                        Text("No deadlines yet")
                            .font(.settleBody)
                            .foregroundStyle(.muted)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 60)
                }
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 40)
        }
        .background(Color.ground.ignoresSafeArea())
        .navigationTitle("Deadlines")
    }

    private func deadlineRow(_ deadline: Deadline) -> some View {
        Card {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(deadline.title)
                        .font(.settleBodyMedium)
                        .foregroundStyle(.ink)
                    if let office = deadline.office {
                        Text(office)
                            .font(.settleSecondary)
                            .foregroundStyle(.muted)
                    }
                }
                Spacer()
                if deadline.isClosed {
                    StatusChip(title: "Done", kind: .ready)
                } else if let date = deadline.dueOn {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(date, style: .date)
                            .font(.settleSecondaryMedium)
                            .foregroundStyle(.ink)
                        if let days = deadline.daysLeft {
                            Text("\(days) days")
                                .font(.settleSecondary)
                                .foregroundStyle(days <= 2 ? Color.actionText : Color.muted)
                        }
                    }
                } else {
                    Text("Date not known yet")
                        .font(.settleSecondary)
                        .foregroundStyle(.warnText)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.warnTint, in: .capsule)
                }
            }
        }
    }
}
