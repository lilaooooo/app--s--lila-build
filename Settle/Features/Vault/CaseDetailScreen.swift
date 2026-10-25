import SwiftUI

/// C2 Case detail. Appointment, checklist, timeline.
struct CaseDetailScreen: View {
    let settleCase: SettleCase
    var deadlines: [Deadline] = []
    var onSetStatus: (Letter, LetterStatus) -> Void = { _, _ in }
    var onDocumentTap: (Document) -> Void = { _ in }
    var onMissingTap: (RequiredDocument) -> Void = { _ in }
    var onLetterTap: (Letter) -> Void = { _ in }
    var onPrepareAppointmentPack: () -> Void = {}

    private struct Event: Identifiable {
        let id = UUID()
        let date: Date
        let title: String
        let icon: String
        let letter: Letter?
    }

    private var history: [Event] {
        var events: [Event] = []
        for l in settleCase.letters {
            events.append(Event(date: l.receivedOn, title: "Letter from \(l.office ?? settleCase.title)", icon: "envelope.fill", letter: l))
            if let sent = l.replyDraft?.sentOn, let channel = l.replyDraft?.channel {
                events.append(Event(date: sent, title: "You replied via \(channel.recipientLabel)", icon: "paperplane.fill", letter: nil))
            }
        }
        return events.sorted { $0.date > $1.date }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.section) {
                // Appointment card
                if let appointment = settleCase.appointment {
                    Card(fill: .okTint, border: .olive.opacity(0.3)) {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Image(systemName: "calendar")
                                    .foregroundStyle(.okText)
                                Text("Appointment")
                                    .font(.settleLabel)
                                    .foregroundStyle(.okText)
                            }
                            Text(appointment.formatted(date: .long, time: .shortened))
                                .font(.settleBodyMedium)
                                .foregroundStyle(.ink)
                            if let office = settleCase.office {
                                Text(office)
                                    .font(.settleSecondary)
                                    .foregroundStyle(.muted)
                            }
                            ReadinessBar(ready: settleCase.readyCount, total: settleCase.requiredDocuments.count)
                        }
                    }
                }

                // Checklist
                if !settleCase.requiredDocuments.isEmpty {
                    VStack(alignment: .leading, spacing: Space.stack) {
                        SectionHeader(title: "Bring to your appointment")
                        ForEach(settleCase.requiredDocuments) { req in
                            ChecklistRow(
                                title: req.title,
                                detail: req.status == .ready ? "\(req.pageCount) page\(req.pageCount == 1 ? "" : "s")" : nil,
                                status: req.status
                            ) {
                                if req.status == .missing {
                                    onMissingTap(req)
                                }
                            }
                            if req.id != settleCase.requiredDocuments.last?.id {
                                RowDivider()
                            }
                        }
                    }
                }

                // Deadlines
                if !deadlines.isEmpty {
                    VStack(alignment: .leading, spacing: Space.stack) {
                        SectionHeader(title: "Deadlines")
                        ForEach(deadlines) { d in
                            ListRow(
                                title: d.title,
                                subtitle: d.dueOn?.formatted(date: .long, time: .omitted) ?? "Date not known yet",
                                icon: "calendar"
                            ) {
                                StatusChip(title: d.statusText, kind: d.urgency.chipKind)
                            }
                        }
                    }
                }

                // Communication history, newest first
                if !history.isEmpty {
                    VStack(alignment: .leading, spacing: Space.stack) {
                        SectionHeader(title: "History")
                        ForEach(history) { e in
                            HStack(alignment: .top, spacing: 12) {
                                Button { e.letter.map(onLetterTap) } label: {
                                    ListRow(title: e.title, subtitle: e.date.formatted(date: .abbreviated, time: .omitted), icon: e.icon)
                                }
                                .buttonStyle(.plain)
                                .disabled(e.letter == nil)
                                if let letter = e.letter {
                                    Menu {
                                        Button("Needs action") { onSetStatus(letter, .needsAction) }
                                        Button("Waiting for the office") { onSetStatus(letter, .waiting) }
                                        Button("Done") { onSetStatus(letter, .done) }
                                    } label: {
                                        StatusChip(title: letter.status.label, kind: letter.status == .done ? .ready : letter.status == .waiting ? .info : .actionNeeded)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 100)
            .padding(.top, Space.top)
        }
        .safeAreaInset(edge: .bottom) {
            if settleCase.appointment != nil {
                PrimaryButton(title: "Prepare appointment pack", icon: "doc.on.doc") {
                    onPrepareAppointmentPack()
                }
                .padding(.horizontal, Space.screenEdge)
                .padding(.vertical, 12)
                .background(Color.ground)
            }
        }
        .background(Color.ground.ignoresSafeArea())
        .navigationTitle(settleCase.title)
        .navigationBarTitleDisplayMode(.large)
    }
}
