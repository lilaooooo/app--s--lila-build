import SwiftUI
import VisionKit

// SPEC.md B2: VNDocumentCameraViewController wrapper.
// Also accepts PDF and images from Files and Photos via the share sheet.

/// UIViewControllerRepresentable wrapper for VisionKit's document camera.
struct DocumentScanner: UIViewControllerRepresentable {
    var onScan: ([UIImage]) -> Void
    var onCancel: () -> Void

    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let vc = VNDocumentCameraViewController()
        vc.delegate = context.coordinator
        return vc
    }

    func updateUIViewController(_ vc: VNDocumentCameraViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onScan: onScan, onCancel: onCancel)
    }

    final class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        let onScan: ([UIImage]) -> Void
        let onCancel: () -> Void

        init(onScan: @escaping ([UIImage]) -> Void, onCancel: @escaping () -> Void) {
            self.onScan = onScan
            self.onCancel = onCancel
        }

        func documentCameraViewController(
            _ controller: VNDocumentCameraViewController,
            didFinishWith scan: VNDocumentCameraScan
        ) {
            // Extract page images immediately, then let the scan object release.
            var pages: [UIImage] = []
            for i in 0..<scan.pageCount {
                pages.append(scan.imageOfPage(at: i))
            }
            onScan(pages)
        }

        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            onCancel()
        }

        func documentCameraViewController(
            _ controller: VNDocumentCameraViewController,
            didFailWithError error: Error
        ) {
            onCancel()
        }
    }
}

/// Saves scanned page images to FileStore and returns the file names.
enum ScanSaver {

    static func savePages(_ images: [UIImage], prefix: String = UUID().uuidString) -> [String] {
        var names: [String] = []
        for (i, image) in images.enumerated() {
            let name = "\(prefix)_p\(i + 1).jpg"
            if let data = image.jpegData(compressionQuality: 0.85) {
                try? FileStore.shared.save(data, name: name)
                names.append(name)
            }
        }
        return names
    }
}
