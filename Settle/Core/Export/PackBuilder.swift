import UIKit
import PDFKit
import os

// SPEC.md C5: build an appointment pack PDF from stored documents.
// Built entirely on the device with PDFKit. No upload (P1).

private let logger = Logger(subsystem: "app.settle", category: "packbuilder")

enum PackBuilder {

    struct PackItem {
        let title: String
        let pageFiles: [String]
    }

    /// Build a PDF containing all pack items, with a cover page checklist.
    /// Returns the PDF data.
    static func buildPDF(
        caseTitle: String,
        office: String?,
        appointment: Date?,
        items: [PackItem]
    ) -> Data {
        let pageRect = CGRect(x: 0, y: 0, width: 595, height: 842) // A4
        let margin: CGFloat = 50
        let contentRect = pageRect.insetBy(dx: margin, dy: margin)

        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        let data = renderer.pdfData { context in
            // Cover page with checklist
            context.beginPage()
            drawCoverPage(
                context: context,
                rect: contentRect,
                caseTitle: caseTitle,
                office: office,
                appointment: appointment,
                items: items
            )

            // Document pages
            for item in items {
                for fileName in item.pageFiles {
                    guard let imageData = FileStore.shared.read(name: fileName),
                          let image = UIImage(data: imageData) else {
                        // Missing file — draw a placeholder page
                        context.beginPage()
                        drawPlaceholder(context: context, rect: contentRect, title: item.title, fileName: fileName)
                        continue
                    }
                    context.beginPage()
                    drawImage(image, in: pageRect, margin: margin)
                }
            }
        }

        logger.info("Pack PDF built: \(data.count) bytes, \(items.count) items")
        return data
    }

    // MARK: - Drawing

    private static func drawCoverPage(
        context: UIGraphicsPDFRendererContext,
        rect: CGRect,
        caseTitle: String,
        office: String?,
        appointment: Date?,
        items: [PackItem]
    ) {
        var y = rect.minY

        // Title
        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 22, weight: .bold),
            .foregroundColor: UIColor.black,
        ]
        let title = "Appointment Pack: \(caseTitle)"
        let titleSize = (title as NSString).boundingRect(
            with: CGSize(width: rect.width, height: .greatestFiniteMagnitude),
            options: .usesLineFragmentOrigin,
            attributes: titleAttrs,
            context: nil
        )
        (title as NSString).draw(in: CGRect(x: rect.minX, y: y, width: rect.width, height: titleSize.height), withAttributes: titleAttrs)
        y += titleSize.height + 12

        // Office and date
        let detailAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14),
            .foregroundColor: UIColor.darkGray,
        ]
        if let office {
            let line = "Office: \(office)"
            (line as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: detailAttrs)
            y += 20
        }
        if let appointment {
            let line = "Date: \(appointment.formatted(date: .long, time: .shortened))"
            (line as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: detailAttrs)
            y += 20
        }
        y += 16

        // Checklist
        let checkAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 13),
            .foregroundColor: UIColor.black,
        ]
        let headerAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14, weight: .semibold),
            .foregroundColor: UIColor.black,
        ]
        ("Documents to bring:" as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: headerAttrs)
        y += 24

        for item in items {
            let pages = item.pageFiles.count
            let line = "☐  \(item.title)  (\(pages) page\(pages == 1 ? "" : "s"))"
            (line as NSString).draw(at: CGPoint(x: rect.minX + 8, y: y), withAttributes: checkAttrs)
            y += 20
        }

        // Total
        y += 8
        let totalPages = items.reduce(0) { $0 + $1.pageFiles.count }
        let totalLine = "Total: \(totalPages) pages"
        (totalLine as NSString).draw(at: CGPoint(x: rect.minX + 8, y: y), withAttributes: detailAttrs)
    }

    private static func drawImage(_ image: UIImage, in pageRect: CGRect, margin: CGFloat) {
        let contentRect = pageRect.insetBy(dx: margin, dy: margin)
        let imageSize = image.size
        let scale = min(contentRect.width / imageSize.width, contentRect.height / imageSize.height)
        let scaledSize = CGSize(width: imageSize.width * scale, height: imageSize.height * scale)
        let origin = CGPoint(
            x: contentRect.midX - scaledSize.width / 2,
            y: contentRect.midY - scaledSize.height / 2
        )
        image.draw(in: CGRect(origin: origin, size: scaledSize))
    }

    private static func drawPlaceholder(
        context: UIGraphicsPDFRendererContext,
        rect: CGRect,
        title: String,
        fileName: String
    ) {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14),
            .foregroundColor: UIColor.gray,
        ]
        let text = "[\(title) — \(fileName) not found]"
        (text as NSString).draw(at: CGPoint(x: rect.minX, y: rect.midY), withAttributes: attrs)
    }
}
