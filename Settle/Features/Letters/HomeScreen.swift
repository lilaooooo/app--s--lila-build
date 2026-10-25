import SwiftUI

/// A8 (first use) and B1 (Home). Tab bar is outside this view.
struct HomeScreen: View {
    var name: String = ""
    let cases: [SettleCase]
    let deadlines: [Deadline]
    var onScan: () -> Void
    var onCaseSelected: (SettleCase) -> Void
    var onLetterSelected: (Letter) -> Void
    @State private var appeared = false

    private struct TodoItem: Identifiable {
        let id = UUID()
        let title: String
        let subtitle: String
        let icon: String
        let chip: String
        let kind: StatusChip.Kind
        let sort: Int
        let procedure: SettleCase
    }

    private var todos: [TodoItem] {
        let cal = Calendar.current
        var items: [TodoItem] = []
        for c in cases {
            for l in c.letters where l.status == .needsAction || l.status == .new {
                var chip = "Action needed"
                var kind = StatusChip.Kind.actionNeeded
                var sort = 500
                if let date = l.analysis?.deadlines.first?.date {
                    let d = cal.dateComponents([.day], from: cal.startOfDay(for: .now), to: cal.startOfDay(for: date)).day ?? 0
                    chip = d < 0 ? "Overdue" : d == 0 ? "Today" : d == 1 ? "Tomorrow" : "In \(d) days"
                    kind = d <= 3 ? .urgent : .actionNeeded
                    sort = d
                }
                let who = l.office ?? c.title
                items.append(TodoItem(title: l.status == .new ? "Review the letter from \(who)" : "Reply to \(who)",
                                      subtitle: c.title, icon: "envelope.fill", chip: chip, kind: kind, sort: sort, procedure: c))
            }
            for r in c.missingDocuments {
                items.append(TodoItem(title: "Add \(r.title.lowercased())", subtitle: c.title, icon: "doc.badge.plus",
                                      chip: "Missing", kind: .missing, sort: 1000, procedure: c))
            }
        }
        return items.sorted { $0.sort < $1.sort }
    }

    private var sortedProcedures: [SettleCase] {
        cases.sorted { ($0.needsAttention ? 0 : 1) < ($1.needsAttention ? 0 : 1) }
    }

    private var subtitle: String {
        if cases.isEmpty { return "Your first letter is the hardest. Let's take it step by step." }
        let n = todos.count
        if n == 0 { return "Nothing urgent. You're doing great." }
        return (n == 1 ? "One thing to do" : "\(n) things to do") + ". You've got this."
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.section) {
                ScreenSubtitle(text: subtitle)

                if cases.isEmpty {
                    emptyState
                }

                if !todos.isEmpty {
                    VStack(alignment: .leading, spacing: Space.stack) {
                        SectionHeader(title: "To do")
                        ForEach(todos) { t in
                            Button { onCaseSelected(t.procedure) } label: {
                                Card(fill: .actionTint.opacity(0.55), border: .action.opacity(0.25)) {
                                    HStack(spacing: 12) {
                                        IconTile(systemName: t.icon, fill: .actionTint, color: .actionText)
                                        VStack(alignment: .leading, spacing: 6) {
                                            Text(t.title).font(.settleBodyMedium).foregroundStyle(.ink)
                                            Text(t.subtitle).font(.settleSecondary).foregroundStyle(.muted)
                                            StatusChip(title: t.chip, kind: t.kind)
                                        }
                                        Spacer(minLength: 0)
                                        Image(systemName: "chevron.right").foregroundStyle(.muted)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .staggerIn(appeared: appeared, index: 0)
                }

                if !cases.isEmpty {
                    VStack(alignment: .leading, spacing: Space.stack) {
                        SectionHeader(title: "Your procedures")
                        ForEach(sortedProcedures) { c in
                            Button { onCaseSelected(c) } label: {
                                Card {
                                    HStack(spacing: 12) {
                                        IconTile(systemName: c.kind.icon)
                                        VStack(alignment: .leading, spacing: 6) {
                                            Text(c.title).font(.settleBodyMedium).foregroundStyle(.ink)
                                            if let office = c.office {
                                                Text(office).font(.settleSecondary).foregroundStyle(.muted)
                                            }
                                            StatusChip(title: c.statusChip.title, kind: c.statusChip.kind)
                                        }
                                        Spacer(minLength: 0)
                                        Image(systemName: "chevron.right").foregroundStyle(.muted)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 100)
            .padding(.top, Space.top)
        }
        .safeAreaInset(edge: .bottom, alignment: .center) {
            PrimaryButton(title: "Scan a letter", icon: "camera.viewfinder") { onScan() }
                .padding(.horizontal, Space.screenEdge)
                .padding(.vertical, 12)
                .background(Color.ground)
        }
        .background(Color.ground.ignoresSafeArea())
        .navigationTitle(name.isEmpty ? "Welcome" : "Welcome, \(name)")
        .navigationBarTitleDisplayMode(.large)
        .onAppear { withAnimation(.easeOut(duration: 0.4)) { appeared = true } }
    }

    // MARK: - Empty state (A8)

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: Space.stack) {
            Illustration(name: "illEmpty", height: 170)
                .frame(maxWidth: .infinity)
            Text("No letters yet.")
                .font(Serif.regular(26))
                .foregroundStyle(.ink)
                .padding(.bottom, 8)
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
