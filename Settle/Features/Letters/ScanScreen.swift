import SwiftUI
import PhotosUI

// SPEC.md B2: Scan. VNDocumentCameraViewController + accept from Files/Photos.

struct ScanScreen: View {
    var onDismiss: () -> Void
    var onScanned: (([String], String, Double) -> Void)? // (pageFiles, ocrText, confidence)

    @State private var showCamera = true
    @State private var showFilePicker = false
    @State private var showPhotoPicker = false
    @State private var isProcessing = false
    @State private var selectedPhotos: [PhotosPickerItem] = []

    var body: some View {
        ZStack {
            Color.ground.ignoresSafeArea()

            if isProcessing {
                VStack(spacing: 16) {
                    ProgressView()
                    Text("Reading text…")
                        .font(.settleBody)
                        .foregroundStyle(.muted)
                }
            } else {
                VStack(spacing: 24) {
                    Spacer()
                    Text("Add a letter")
                        .font(Serif.regular(30))
                        .foregroundStyle(.ink)

                    VStack(spacing: 12) {
                        PrimaryButton(title: "Scan with camera", icon: "camera.viewfinder") {
                            showCamera = true
                        }
                        SecondaryButton(title: "From Files", icon: "folder") {
                            showFilePicker = true
                        }
                        PhotosPicker(
                            selection: $selectedPhotos,
                            maxSelectionCount: 10,
                            matching: .images
                        ) {
                            HStack(spacing: 8) {
                                Image(systemName: "photo")
                                Text("From Photos")
                            }
                            .font(.settleButton)
                            .foregroundStyle(.ink)
                            .frame(maxWidth: .infinity, minHeight: Hit.min)
                            .background(Color.card, in: .rect(cornerRadius: Radius.button))
                            .overlay {
                                RoundedRectangle(cornerRadius: Radius.button)
                                    .stroke(Color.cardBorder, lineWidth: 1)
                            }
                        }
                    }
                    .padding(.horizontal, Space.screenEdge)

                    Spacer()
                    SecondaryButton(title: "Cancel") { onDismiss() }
                        .padding(.horizontal, Space.screenEdge)
                        .padding(.bottom, 16)
                }
            }
        }
        .sheet(isPresented: $showCamera) {
            DocumentScanner(
                onScan: { images in
                    showCamera = false
                    processImages(images)
                },
                onCancel: {
                    showCamera = false
                }
            )
        }
        .fileImporter(isPresented: $showFilePicker, allowedContentTypes: [.pdf, .image], allowsMultipleSelection: true) { result in
            if case .success(let urls) = result {
                importFiles(urls)
            }
        }
        .onChange(of: selectedPhotos) { _, newItems in
            guard !newItems.isEmpty else { return }
            importPhotos(newItems)
            selectedPhotos = []
        }
        .navigationBarBackButtonHidden()
    }

    // MARK: - Processing

    private func processImages(_ images: [UIImage]) {
        isProcessing = true
        Task {
            let pageFiles = ScanSaver.savePages(images)
            let cgImages = images.compactMap { $0.cgImage }
            let (text, confidence) = (try? await OCRService.recognizePages(cgImages)) ?? ("", 0)
            isProcessing = false
            onScanned?(pageFiles, text, confidence)
            onDismiss()
        }
    }

    private func importFiles(_ urls: [URL]) {
        isProcessing = true
        Task {
            var images: [UIImage] = []
            for url in urls {
                guard url.startAccessingSecurityScopedResource() else { continue }
                defer { url.stopAccessingSecurityScopedResource() }
                if let data = try? Data(contentsOf: url), let img = UIImage(data: data) {
                    images.append(img)
                }
                // ponytail: PDF import extracts first page only. Multi-page PDF support when needed.
            }
            processImages(images)
        }
    }

    private func importPhotos(_ items: [PhotosPickerItem]) {
        isProcessing = true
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
}
