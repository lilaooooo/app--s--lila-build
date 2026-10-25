import SwiftUI

/// B8 Deadlines. A month calendar on top, then the dates grouped by urgency.
struct DeadlinesScreen: View {
    let deadlines: [Deadline]
    var onAddToCalendar: () -> Void = {}
    var onSelect: (Deadline) -> Void = { _ in }

    @State private var month = Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: .now)) ?? .now

    private var subtitle: String {
        if deadlines.isEmpty { return "Nothing due. Enjoy the calm." }
        if deadlines.contains(where: { $0.urgency == .overdue }) { return "A late one is still fixable. Start with the first." }
        return "Small steps, one date at a time."
    }

    private var sorted: [Deadline] {
        deadlines.sorted { ($0.dueOn ?? .distantFuture) < ($1.dueOn ?? .distantFuture) }
    }
    private func group(_ kinds: [Urgency]) -> [Deadline] { sorted.filter { kinds.contains($0.urgency) } }
    private var hasDatedOpen: Bool { deadlines.contains { !$0.isClosed && $0.dueOn != nil } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.section) {
                ScreenSubtitle(text: subtitle)

                MonthCalendar(month: $month, deadlines: deadlines)

                if deadlines.isEmpty {
                    Illustration(name: "illDeadline", height: 170)
                        .frame(maxWidth: .infinity)
                }

                section("Needs attention", group([.overdue, .urgent]))
                section("Coming up", group([.soon, .later]))
                section("Date to confirm", group([.unknown]))
                section("Done", group([.done]))
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 40)
            .padding(.top, Space.top)
        }
        .safeAreaInset(edge: .bottom) {
            if hasDatedOpen {
                PrimaryButton(title: "Add all to my calendar", icon: "calendar.badge.plus") {
                    onAddToCalendar()
                }
                .padding(.horizontal, Space.screenEdge)
                .padding(.vertical, 12)
                .background(Color.ground)
            }
        }
        .background(Color.ground.ignoresSafeArea())
        .navigationTitle("Deadlines")
    }

    @ViewBuilder
    private func section(_ title: String, _ items: [Deadline]) -> some View {
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: Space.stack) {
                SectionHeader(title: title)
                ForEach(items) { d in
                    Button { onSelect(d) } label: { row(d) }
                        .buttonStyle(.plain)
                }
            }
        }
    }

    private func row(_ d: Deadline) -> some View {
        let u = d.urgency
        return Card {
            HStack(spacing: 14) {
                VStack(spacing: 0) {
                    if let due = d.dueOn {
                        Text(due.formatted(.dateTime.month(.abbreviated)).uppercased())
                            .font(.system(size: 11, weight: .semibold))
                        Text(due.formatted(.dateTime.day()))
                            .font(Serif.regular(26))
                    } else {
                        Image(systemName: "questionmark").font(.system(size: 20, weight: .medium))
                    }
                }
                .foregroundStyle(u.text)
                .frame(width: 54, height: 60)
                .background(u.tint, in: .rect(cornerRadius: 14))

                VStack(alignment: .leading, spacing: 6) {
                    Text(d.title)
                        .font(.settleBodyMedium)
                        .foregroundStyle(u == .done ? Color.muted : Color.ink)
                        .strikethrough(u == .done)
                    if let office = d.office {
                        Text(office).font(.settleSecondary).foregroundStyle(.muted)
                    }
                    StatusChip(title: d.statusText, kind: u.chipKind)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").foregroundStyle(.muted)
            }
        }
        .opacity(u == .done ? 0.7 : 1)
        .accessibilityElement(children: .combine)
    }
}

/// Month grid. Days with a deadline are filled in the color of their urgency.
private struct MonthCalendar: View {
    @Binding var month: Date
    let deadlines: [Deadline]

    private var cal: Calendar { .current }

    private var days: [Date?] {
        guard let range = cal.range(of: .day, in: .month, for: month),
              let first = cal.date(from: cal.dateComponents([.year, .month], from: month)) else { return [] }
        let lead = (cal.component(.weekday, from: first) - cal.firstWeekday + 7) % 7
        return Array(repeating: nil, count: lead) + range.compactMap { cal.date(byAdding: .day, value: $0 - 1, to: first) }
    }

    private var weekdays: [String] {
        let s = cal.veryShortStandaloneWeekdaySymbols
        return (0..<7).map { s[(cal.firstWeekday - 1 + $0) % 7] }
    }

    private func urgency(on day: Date) -> Urgency? {
        let items = deadlines.filter { d in d.dueOn.map { cal.isDate($0, inSameDayAs: day) } ?? false }
        guard !items.isEmpty else { return nil }
        let order: [Urgency] = [.overdue, .urgent, .soon, .later, .done]
        return order.first { u in items.contains { $0.urgency == u } }
    }

    var body: some View {
        Card {
            VStack(spacing: 14) {
                HStack {
                    Text(month.formatted(.dateTime.month(.wide).year()))
                        .font(Serif.regular(24))
                        .foregroundStyle(.ink)
                    Spacer()
                    stepper("chevron.left", -1)
                    stepper("chevron.right", 1)
                }

                let cols = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
                LazyVGrid(columns: cols, spacing: 6) {
                    ForEach(Array(weekdays.enumerated()), id: \.offset) { _, w in
                        Text(w).font(.settleLabel).foregroundStyle(.muted)
                    }
                    ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                        cell(day)
                    }
                }
            }
        }
        .accessibilityElement(children: .contain)
    }

    private func stepper(_ icon: String, _ delta: Int) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                month = cal.date(byAdding: .month, value: delta, to: month) ?? month
            }
        } label: {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.olive)
                .frame(width: 34, height: 34)
                .background(Color.chipFill, in: .circle)
        }
        .accessibilityLabel(delta < 0 ? "Previous month" : "Next month")
    }

    @ViewBuilder
    private func cell(_ day: Date?) -> some View {
        if let day {
            let u = urgency(on: day)
            let today = cal.isDateInToday(day)
            Text(day.formatted(.dateTime.day()))
                .font(u == nil ? .settleSecondary : .settleSecondaryMedium)
                .foregroundStyle(u?.text ?? Color.ink)
                .frame(maxWidth: .infinity, minHeight: 36)
                .background {
                    if let u { Circle().fill(u == .overdue ? Color.action : u.tint).padding(1) }
                }
                .overlay {
                    if today { Circle().stroke(Color.olive, lineWidth: 1.5).padding(1) }
                }
        } else {
            Color.clear.frame(height: 36)
        }
    }
}
