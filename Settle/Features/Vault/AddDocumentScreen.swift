import SwiftUI

/// C4 Add a document. Sources, type chips, case picker.
struct AddDocumentScreen: View {
    @State private var title = ""
    @State private var selectedType: DocumentType?
    @State private var selectedCaseTitle = ""
    @Environment(\.dismiss) private var dismiss

    let existingCases: [SettleCase]
    var onSave: (String, DocumentType) -> Void = { _, _ in }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.section) {
                    // Source buttons
                    VStack(alignment: .leading, spacing: Space.stack) {
                        SectionHeader(title: "Add from")
                        HStack(spacing: 12) {
                            sourceButton("Scan", icon: "camera.viewfinder")
                            sourceButton("Files", icon: "folder")
                            sourceButton("Photos", icon: "photo")
                        }
                    }

                    // Title
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Title").font(.settleLabel).foregroundStyle(.muted)
                        TextField("e.g. Passport", text: $title)
                            .font(.settleBody)
                            .padding(14)
                            .background(Color.card, in: .rect(cornerRadius: Radius.button))
                            .overlay {
                                RoundedRectangle(cornerRadius: Radius.button)
                                    .stroke(Color.cardBorder, lineWidth: 1)
                            }
                    }

                    // Type chips
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Type").font(.settleLabel).foregroundStyle(.muted)
                        FlowLayout(spacing: 8) {
                            ForEach(DocumentType.allCases) { type in
                                Chip(
                                    title: type.label,
                                    icon: type.icon,
                                    isSelected: selectedType == type
                                ) {
                                    selectedType = type
                                }
                            }
                        }
                    }

                    // Case picker
                    if !existingCases.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Add to case").font(.settleLabel).foregroundStyle(.muted)
                            ForEach(existingCases) { c in
                                Chip(
                                    title: c.title,
                                    isSelected: selectedCaseTitle == c.title
                                ) {
                                    selectedCaseTitle = selectedCaseTitle == c.title ? "" : c.title
                                }
                            }
                        }
                    }

                    FooterNote(text: "Stored only on this iPhone")
                }
                .padding(.horizontal, Space.screenEdge)
                .padding(.bottom, 100)
            }
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(
                    title: "Save to this iPhone",
                    icon: "iphone",
                    isEnabled: !title.isEmpty && selectedType != nil
                ) {
                    if let type = selectedType {
                        onSave(title, type)
                    }
                    dismiss()
                }
                .padding(.horizontal, Space.screenEdge)
                .padding(.vertical, 12)
                .background(.ultraThinMaterial)
            }
            .background(Color.ground.ignoresSafeArea())
            .navigationTitle("Add a document")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(.olive)
                }
            }
        }
    }

    private func sourceButton(_ label: String, icon: String) -> some View {
        Button {} label: {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                Text(label)
                    .font(.settleSecondaryMedium)
            }
            .foregroundStyle(.ink)
            .frame(maxWidth: .infinity, minHeight: 72)
            .background(Color.card, in: .rect(cornerRadius: Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.card)
                    .stroke(Color.cardBorder, lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}
