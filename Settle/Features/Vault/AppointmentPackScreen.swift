import SwiftUI

/// C5 Appointment pack. Warning for missing docs, checklist with live page count.
struct AppointmentPackScreen: View {
    let settleCase: SettleCase
    var onPrintChecklist: () -> Void = {}
    var onCreatePDF: () -> Void = {}
    var onAddMissing: (RequiredDocument) -> Void = { _ in }

    private var totalPages: Int {
        settleCase.requiredDocuments
            .filter { $0.status != .missing }
            .reduce(0) { $0 + $1.pageCount }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.section) {
                // Missing warning
                if !settleCase.missingDocuments.isEmpty {
                    Card(fill: .warnTint, border: .warnText.opacity(0.3)) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 6) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                Text("\(settleCase.missingDocuments.count) document\(settleCase.missingDocuments.count == 1 ? "" : "s") missing")
                                    .font(.settleBodyMedium)
                            }
                            .foregroundStyle(.warnText)

                            ForEach(settleCase.missingDocuments) { doc in
                                Button { onAddMissing(doc) } label: {
                                    HStack {
                                        Text(doc.title)
                                            .font(.settleBody)
                                            .foregroundStyle(.ink)
                                        Spacer()
                                        Text("Add")
                                            .font(.settleSecondaryMedium)
                                            .foregroundStyle(.actionText)
                                    }
                                }
                            }
                        }
                    }
                }

                // Checklist
                VStack(alignment: .leading, spacing: Space.stack) {
                    HStack {
                        SectionHeader(title: "Documents to bring")
                        Spacer()
                        Text("\(totalPages) pages")
                            .font(.settleSecondary)
                            .foregroundStyle(.muted)
                    }
                    ForEach(settleCase.requiredDocuments) { req in
                        ChecklistRow(
                            title: req.title,
                            detail: req.status != .missing ? "\(req.pageCount) pg" : nil,
                            status: req.status
                        )
                        if req.id != settleCase.requiredDocuments.last?.id {
                            RowDivider()
                        }
                    }
                }

                if let office = settleCase.office {
                    FooterNote(text: "In the order required by \(office)")
                }
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 100)
        }
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 12) {
                SecondaryButton(title: "Print checklist", icon: "printer") { onPrintChecklist() }
                PrimaryButton(title: "Create PDF", icon: "doc") { onCreatePDF() }
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.vertical, 12)
            .background(.ultraThinMaterial)
        }
        .background(Color.ground.ignoresSafeArea())
        .navigationTitle("Appointment pack")
        .navigationBarTitleDisplayMode(.inline)
    }
}
