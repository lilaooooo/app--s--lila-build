import SwiftUI
import UIKit

/// C5 Appointment pack. Warning for missing docs, checklist, live page count.
/// AC: PDF is built with PDFKit on the device. No upload.
struct AppointmentPackScreen: View {
    let settleCase: SettleCase
    var onAddMissing: (RequiredDocument) -> Void = { _ in }

    @State private var showShareSheet = false
    @State private var pdfData: Data?

    private var readyDocs: [RequiredDocument] {
        settleCase.requiredDocuments.filter { $0.status != .missing }
    }

    private var totalPages: Int {
        readyDocs.reduce(0) { $0 + $1.pageCount }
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
            .padding(.top, Space.top)
        }
        .safeAreaInset(edge: .bottom) {
            EqualWidthRow {
                SecondaryButton(title: "Print checklist", icon: "printer") {
                    printChecklist()
                }
            } second: {
                PrimaryButton(title: "Create PDF", icon: "doc") {
                    buildAndSharePDF()
                }
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.vertical, 12)
            .background(Color.ground)
        }
        .background(Color.ground.ignoresSafeArea())
        .navigationTitle("Appointment pack")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showShareSheet) {
            if let pdfData {
                ShareSheet(items: [pdfData])
            }
        }
    }

    // MARK: - PDF (on device only, no upload — AC C5)

    private func buildAndSharePDF() {
        let items = readyDocs.map { req -> PackBuilder.PackItem in
            // Find the actual document's page files via the linked ID
            let docPageFiles: [String]
            if let docID = req.linkedDocumentID,
               let doc = settleCase.documents.first(where: { $0.id == docID }) {
                docPageFiles = doc.pageFiles
            } else {
                docPageFiles = []
            }
            return PackBuilder.PackItem(title: req.title, pageFiles: docPageFiles)
        }

        pdfData = PackBuilder.buildPDF(
            caseTitle: settleCase.title,
            office: settleCase.office,
            appointment: settleCase.appointment,
            items: items
        )
        showShareSheet = true
    }

    private func printChecklist() {
        // Build a text-only PDF of just the checklist, then open print
        let text = settleCase.requiredDocuments.map { req in
            let status = req.status == .missing ? "✗" : "✓"
            return "\(status) \(req.title)"
        }.joined(separator: "\n")

        let printController = UIPrintInteractionController.shared
        printController.printingItem = text.data(using: .utf8)
        printController.present(animated: true)
    }
}

/// UIKit share sheet wrapper.
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
