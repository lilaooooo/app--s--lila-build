import SwiftUI

/// C3 Document detail.
struct DocumentDetailScreen: View {
    let document: Document
    @State private var showPreview = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.section) {
                // Page preview, tap the eye icon to view full screen
                RoundedRectangle(cornerRadius: Radius.card)
                    .fill(Color.chipFill)
                    .frame(height: 240)
                    .overlay {
                        VStack(spacing: 8) {
                            Image(systemName: "doc.text.fill")
                                .font(.system(size: 36))
                                .foregroundStyle(.muted)
                            Text("\(document.pageCount) page\(document.pageCount == 1 ? "" : "s")")
                                .font(.settleSecondary)
                                .foregroundStyle(.muted)
                        }
                    }
                    .overlay(alignment: .topTrailing) {
                        Button { showPreview = true } label: {
                            Image(systemName: "eye")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(.ink)
                                .frame(width: 32, height: 32)
                                .background(.ultraThinMaterial, in: .circle)
                        }
                        .padding(10)
                        .accessibilityLabel("Preview \(document.title)")
                    }

                // Details
                VStack(alignment: .leading, spacing: 14) {
                    detailRow("Type", document.type.label)
                    RowDivider()
                    detailRow("Added", document.addedOn.formatted(date: .abbreviated, time: .omitted))
                    if let issuedBy = document.issuedBy {
                        RowDivider()
                        detailRow("Issued by", issuedBy)
                    }
                    if let expiresOn = document.expiresOn {
                        RowDivider()
                        detailRow("Expires", expiresOn.formatted(date: .long, time: .omitted))
                        Text("Reminder 6 months before")
                            .font(.settleSecondary)
                            .foregroundStyle(.muted)
                            .padding(.leading, 4)
                    }
                }

                // Used in cases
                if !document.usedInCaseTitles.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Used in")
                            .font(.settleLabel)
                            .foregroundStyle(.muted)
                        FlowLayout(spacing: 8) {
                            ForEach(document.usedInCaseTitles, id: \.self) { title in
                                Chip(title: title)
                            }
                        }
                    }
                }

                FooterNote(text: "Stored only on this iPhone")
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 100)
            .padding(.top, Space.top)
        }
        .safeAreaInset(edge: .bottom) {
            EqualWidthRow {
                SecondaryButton(title: "Share", icon: "square.and.arrow.up") {}
            } second: {
                PrimaryButton(title: "Add to pack", icon: "doc.on.doc") {}
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.vertical, 12)
            .background(Color.ground)
        }
        .background(Color.ground.ignoresSafeArea())
        .navigationTitle(document.title)
        .navigationBarTitleDisplayMode(.large)
        .fullScreenCover(isPresented: $showPreview) {
            DocumentPageViewer(document: document)
        }
    }

    private func detailRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.settleSecondary)
                .foregroundStyle(.muted)
            Spacer()
            Text(value)
                .font(.settleBodyMedium)
                .foregroundStyle(.ink)
        }
    }
}
