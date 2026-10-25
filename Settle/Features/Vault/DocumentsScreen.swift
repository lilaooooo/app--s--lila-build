import SwiftUI

/// C1 Documents. Badge, search, cases grid, recently added.
struct DocumentsScreen: View {
    let cases: [SettleCase]
    let documents: [Document]
    var letters: [Letter] = []
    var onLetterSelected: (Letter) -> Void = { _ in }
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

    private var subtitle: String { "Everything safe on your iPhone, ready when an office asks." }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.section) {
                ScreenSubtitle(text: subtitle)

                StoredOnDeviceBadge()
                    .frame(maxWidth: .infinity, alignment: .center)

                if !cases.isEmpty {
                    VStack(alignment: .leading, spacing: Space.stack) {
                        SectionHeader(title: "Folders")
                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                            ForEach(cases) { c in
                                Button { onCaseSelected(c) } label: {
                                    VStack(alignment: .leading, spacing: 8) {
                                        IconTile(systemName: "folder.fill", size: 36)
                                        Text(c.title)
                                            .font(.settleBodyMedium)
                                            .foregroundStyle(.ink)
                                            .lineLimit(2, reservesSpace: true)
                                        Text("\(c.documents.count) document\(c.documents.count == 1 ? "" : "s")")
                                            .font(.settleSecondary)
                                            .foregroundStyle(.muted)
                                    }
                                    .frame(maxWidth: .infinity, minHeight: 124, alignment: .topLeading)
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

                if !letters.isEmpty && search.isEmpty {
                    VStack(alignment: .leading, spacing: Space.stack) {
                        SectionHeader(title: "Letters")
                        ForEach(letters) { l in
                            Button { onLetterSelected(l) } label: {
                                ListRow(
                                    title: l.office ?? "Letter",
                                    subtitle: l.analysis?.headline.isEmpty == false ? l.analysis?.headline : l.receivedOn.formatted(date: .abbreviated, time: .omitted),
                                    icon: "envelope.fill"
                                ) {
                                    Image(systemName: "chevron.right").foregroundStyle(.muted)
                                }
                            }
                            .buttonStyle(.plain)
                            if l.id != letters.last?.id { RowDivider() }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: Space.stack) {
                    SectionHeader(title: "Documents")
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
            .padding(.top, Space.top)
        }
        .searchable(text: $search, prompt: "Search documents and letters")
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
