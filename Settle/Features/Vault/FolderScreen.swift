import SwiftUI

/// The documents stored for one procedure. Storage only, no statuses.
struct FolderScreen: View {
    let folder: SettleCase
    var onDocumentSelected: (Document) -> Void = { _ in }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.stack) {
                if folder.documents.isEmpty {
                    Text("No documents in this folder yet.")
                        .font(.settleBody)
                        .foregroundStyle(.muted)
                }
                ForEach(folder.documents) { doc in
                    Button { onDocumentSelected(doc) } label: {
                        ListRow(title: doc.title, subtitle: doc.type.label, icon: doc.type.icon)
                    }
                    .buttonStyle(.plain)
                    if doc.id != folder.documents.last?.id { RowDivider() }
                }
            }
            .padding(.horizontal, Space.screenEdge)
            .padding(.bottom, 40)
            .padding(.top, Space.top)
        }
        .background(Color.ground.ignoresSafeArea())
        .navigationTitle(folder.title)
    }
}
