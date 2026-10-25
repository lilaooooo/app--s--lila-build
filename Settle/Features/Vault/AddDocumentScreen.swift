import SwiftUI
import SwiftData
import PhotosUI

/// C4 Add a document. Sources: Scan, Files, Photos. Type chips, case picker.
/// AC: adding a document makes no network call.
struct AddDocumentScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var selectedType: DocumentType?
    @State private var selectedCaseID: UUID?
    @State private var pageFiles: [String] = []
    @State private var ocrText = ""
    @State private var detectedExpiry: Date?

    @State private var showCamera = false
    @State private var showFilePicker = false
    @State private var selectedPhotos: [PhotosPickerItem] = []
    @State private var isProcessing = false

    let existingCases: [SettleCase]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.section) {
                    // Source buttons
                    VStack(alignment: .leading, spacing: Space.stack) {
                        SectionHeader(title: "Add from")
                        HStack(spacing: 12) {
                            sourceButton("Scan", icon: "camera.viewfinder") { showCamera = true }
                            sourceButton("Files", icon: "folder") { showFilePicker = true }

                            PhotosPicker(selection: $selectedPhotos, maxSelectionCount: 10, matching: .images) {
                                VStack(spacing: 8) {
                                    Image(systemName: "photo").font(.system(size: 22))
                                    Text("Photos").font(.settleSecondaryMedium)
                                }
                                .foregroundStyle(.ink)
                                .frame(maxWidth: .infinity, minHeight: 72)
                                .background(Color.card, in: .rect(cornerRadius: Radius.card))
                                .overlay {
                                    RoundedRectangle(cornerRadius: Radius.card)
                                        .stroke(Color.cardBorder, lineWidth: 1)
                                }
                            }
                        }
                    }

                    // Page count badge
                    if !pageFiles.isEmpty {
                        StatusChip(title: "\(pageFiles.count) page\(pageFiles.count == 1 ? "" : "s") scanned", kind: .ready)
                    }

                    if isProcessing {
                        HStack(spacing: 8) {
                            ProgressView().controlSize(.small)
                            Text("Reading document…").font(.settleSecondary).foregroundStyle(.muted)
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
                                Chip(title: type.label, icon: type.icon, isSelected: selectedType == type) {
                                    selectedType = type
                                }
                            }
                        }
                    }

                    // Detected expiry (from OCR)
                    if let detectedExpiry {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Expiry date detected").font(.settleLabel).foregroundStyle(.muted)
                            Text(detectedExpiry.formatted(date: .long, time: .omitted))
                                .font(.settleBody)
                                .foregroundStyle(.ink)
                            Text("Check this is correct before saving.")
                                .font(.settleSecondary)
                                .foregroundStyle(.warnText)
                        }
                    }

                    // Case picker
                    if !existingCases.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Add to case").font(.settleLabel).foregroundStyle(.muted)
                            FlowLayout(spacing: 8) {
                                ForEach(existingCases) { c in
                                    Chip(title: c.title, isSelected: selectedCaseID == c.id) {
                                        selectedCaseID = selectedCaseID == c.id ? nil : c.id
                                    }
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
                PrimaryButton(
                    title: "Save to this iPhone",
                    icon: "iphone",
                    isEnabled: !title.isEmpty && selectedType != nil
                ) {
                    saveDocument()
                }
                .padding(.horizontal, Space.screenEdge)
                .padding(.vertical, 12)
                .background(Color.ground)
            }
            .background(Color.ground.ignoresSafeArea())
            .navigationTitle("Add a document")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.foregroundStyle(.olive)
                }
            }
            .sheet(isPresented: $showCamera) {
                DocumentScanner(
                    onScan: { images in
                        showCamera = false
                        processImages(images)
                    },
                    onCancel: { showCamera = false }
                )
            }
            .fileImporter(isPresented: $showFilePicker, allowedContentTypes: [.pdf, .image], allowsMultipleSelection: true) { result in
                if case .success(let urls) = result { importFiles(urls) }
            }
            .onChange(of: selectedPhotos) { _, items in
                guard !items.isEmpty else { return }
                importPhotos(items)
                selectedPhotos = []
            }
        }
    }

    // MARK: - Save (no network call — AC C4)

    private func saveDocument() {
        guard let type = selectedType else { return }
        let doc = Document(
            title: title,
            type: type,
            pageFiles: pageFiles,
            expiresOn: detectedExpiry
        )
        if let caseID = selectedCaseID, let parentCase = existingCases.first(where: { $0.id == caseID }) {
            doc.parentCase = parentCase
        }
        context.insert(doc)
        try? context.save()
        dismiss()
    }

    // MARK: - Image processing

    private func processImages(_ images: [UIImage]) {
        isProcessing = true
        Task {
            let names = ScanSaver.savePages(images)
            pageFiles.append(contentsOf: names)
            // OCR for expiry detection
            let cgImages = images.compactMap { $0.cgImage }
            if let (text, _) = try? await OCRService.recognizePages(cgImages) {
                ocrText = text
                // ponytail: naive expiry extraction — looks for dd.mm.yyyy patterns
                detectedExpiry = extractDate(from: text)
            }
            isProcessing = false
        }
    }

    private func importFiles(_ urls: [URL]) {
        var images: [UIImage] = []
        for url in urls {
            guard url.startAccessingSecurityScopedResource() else { continue }
            defer { url.stopAccessingSecurityScopedResource() }
            if let data = try? Data(contentsOf: url), let img = UIImage(data: data) {
                images.append(img)
            }
        }
        processImages(images)
    }

    private func importPhotos(_ items: [PhotosPickerItem]) {
        Task {
            var images: [UIImage] = []
            for item in items {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let img = UIImage(data: data) {
                    images.append(img)
                }
            }
            processImages(images)
        }
    }

    /// Naive date extraction from OCR text. Looks for dd.mm.yyyy (German format).
    /// ponytail: upgrade to NSDataDetector or regex if this misses real dates.
    private func extractDate(from text: String) -> Date? {
        let pattern = #"(\d{2})\.(\d{2})\.(\d{4})"#
        guard let match = text.range(of: pattern, options: .regularExpression) else { return nil }
        let parts = text[match].split(separator: ".")
        guard parts.count == 3,
              let day = Int(parts[0]), let month = Int(parts[1]), let year = Int(parts[2]) else { return nil }
        var c = DateComponents()
        c.day = day; c.month = month; c.year = year
        let date = Calendar.current.date(from: c)
        // Only return future dates as expiry
        if let date, date > Date.now { return date }
        return nil
    }

    private func sourceButton(_ label: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon).font(.system(size: 22))
                Text(label).font(.settleSecondaryMedium)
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
