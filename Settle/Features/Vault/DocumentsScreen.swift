import SwiftUI

/// C1 Documents. Badge, search, cases grid, recently added.
struct DocumentsScreen: View {
    let cases: [SettleCase]
    let documents: [Document]
    @State private var search = ""
    var onCaseSelected: (SettleCase) -> Void = { _ in }
    var onDocumentSelected: (Document) -> Void = { _ in }
    var onAdd: () -> Void = {}

    private var filtered: [Document] {
        guard !search.isEmpty else { return documents }
        let q = search.lowercased()
        return documents.filter {
            $0.title.lowercased().contains(q) ||
            $0.type.label.lowercased().contains(q) ||
            ($0.issuedBy?.lowercased().contains(q) ?? false)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.section) {
                StoredOnDeviceBadge()
                    .frame(maxWidth: .infinity, alignment: .center)

                // Cases grid
                if !cases.isEmpty {
                    VStack(alignment: .leading, spacing: Space.stack) {
                        SectionHeader(title: "Cases")
                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                            ForEach(cases) { c in
                                Button { onCaseSelected(c) } label: {
                                    VStack(alignment: .leading, spacing: 8) {
                                        IconTile(systemName: c.kind.icon, size: 36)
                                        Text(c.title)
                                            .font(.settleBodyMedium)
                                            .foregroundStyle(.ink)
                                            .lineLimit(2, reservesSpace: true)
                                        if !c.missingDocuments.isEmpty {
                                            StatusChip(title: "\(c.missingDocuments.count) missing", kind: .missing)
                                        } else if !c.requiredDocuments.isEmpty {
                                            StatusChip(title: "Ready", kind: .ready)
                                        }
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(Space.cardPadding)
                                    .background(Color.card, in: .rect(cornerRadius: Radius.card))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: Radius.card)
                                            .stroke(Color.cardBorder, lineWidth: 1)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

                // Recently added
                VStack(alignment: .leading, spacing: Space.stack) {
                    SectionHeader(title: "Recently added")
                    ForEach(filtered) { doc in
                        Button { onDocumentSelected(doc) } label: {
                            ListRow(title: doc.title, subtitle: doc.type.label, icon: doc.type.icon)
                        }
                        .buttonStyle(.plain)
                        if doc.id != filtered.last?.id {
                            RowDivider()
                        }
                    }
                }
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 40)
        }
        .searchable(text: $search, prompt: "Search documents")
        .background(Color.ground.ignoresSafeArea())
        .navigationTitle("Documents")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { onAdd() } label: {
                    Image(systemName: "plus")
                        .foregroundStyle(.olive)
                }
                .accessibilityLabel("Add document")
            }
        }
    }
}
