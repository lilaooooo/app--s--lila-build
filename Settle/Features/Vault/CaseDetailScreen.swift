import SwiftUI

/// C2 Case detail. Appointment, checklist, timeline.
struct CaseDetailScreen: View {
    let settleCase: SettleCase
    var onDocumentTap: (Document) -> Void = { _ in }
    var onMissingTap: (RequiredDocument) -> Void = { _ in }
    var onLetterTap: (Letter) -> Void = { _ in }
    var onPrepareAppointmentPack: () -> Void = {}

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

                // Letters timeline
                if !settleCase.letters.isEmpty {
                    VStack(alignment: .leading, spacing: Space.stack) {
                        SectionHeader(title: "Letters")
                        ForEach(settleCase.letters) { letter in
                            Button { onLetterTap(letter) } label: {
                                ListRow(
                                    title: letter.office ?? "Letter",
                                    subtitle: letter.receivedOn.formatted(date: .abbreviated, time: .omitted),
                                    icon: "envelope"
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 100)
        }
        .safeAreaInset(edge: .bottom) {
            if settleCase.appointment != nil {
                PrimaryButton(title: "Prepare appointment pack", icon: "doc.on.doc") {
                    onPrepareAppointmentPack()
                }
                .padding(.horizontal, Space.screenEdge)
                .padding(.vertical, 12)
                .background(.ultraThinMaterial)
            }
        }
        .background(Color.ground.ignoresSafeArea())
        .navigationTitle(settleCase.title)
        .navigationBarTitleDisplayMode(.large)
    }
}
