import SwiftUI

/// Full-screen page viewer, reached from the eye icon on a document's thumbnail (C3).
/// Swipe between pages for multi-page documents.
struct DocumentPageViewer: View {
    let document: Document
    @Environment(\.dismiss) private var dismiss
    @State private var currentPage = 0

    var body: some View {
        NavigationStack {
            TabView(selection: $currentPage) {
                ForEach(Array(document.pageFiles.enumerated()), id: \.offset) { index, fileName in
                    pageView(fileName)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: document.pageFiles.count > 1 ? .always : .never))
            .background(Color.black.ignoresSafeArea())
            .navigationTitle(document.pageFiles.count > 1 ? "Page \(currentPage + 1) of \(document.pageFiles.count)" : document.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarBackground(.black, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    @ViewBuilder
    private func pageView(_ fileName: String) -> some View {
        if let data = FileStore.shared.read(name: fileName), let uiImage = UIImage(data: data) {
            ScrollView([.horizontal, .vertical]) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
            }
        } else {
            VStack(spacing: 12) {
                Image(systemName: "doc.text.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(.white.opacity(0.6))
                Text("This page isn't available in the preview build.")
                    .font(.settleSecondary)
                    .foregroundStyle(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Space.screenEdge)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
