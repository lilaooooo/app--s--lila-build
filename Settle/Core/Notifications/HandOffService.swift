import SwiftUI
import MessageUI
import os

// SPEC.md 6.6: channel-based hand-off after approve and send.
// - email: Mail composer with recipient, German text and attachments
// - portal: Copy text, open URL in Safari, show checklist
// - post: PDF letter via PackBuilder, then share sheet

private let logger = Logger(subsystem: "app.settle", category: "handoff")

enum HandOffService {

    enum Result {
        case sent       // Mail composer reported .sent
        case userAction // Portal or post — user confirms manually
        case cancelled
        case failed(String)
    }

    // MARK: - Portal hand-off

    @MainActor
    static func handOffPortal(germanText: String, url: URL) {
        UIPasteboard.general.string = germanText
        UIApplication.shared.open(url)
    }

    // MARK: - Post hand-off (PDF)

    static func buildPostPDF(
        letter: Letter,
        senderName: String,
        senderAddress: String
    ) -> Data? {
        guard let draft = letter.replyDraft else { return nil }

        let pageRect = CGRect(x: 0, y: 0, width: 595.28, height: 841.89) // A4
        let margin: CGFloat = 56.69 // ~20mm

        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)
        return renderer.pdfData { ctx in
            ctx.beginPage()

            let textRect = CGRect(
                x: margin,
                y: margin,
                width: pageRect.width - margin * 2,
                height: pageRect.height - margin * 2
            )

            let style = NSMutableParagraphStyle()
            style.lineSpacing = 4

            let bodyAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 11),
                .paragraphStyle: style,
            ]

            let headerAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 11),
            ]

            var y = textRect.minY

            // Sender
            let sender = "\(senderName)\n\(senderAddress)"
            let senderSize = drawText(sender, at: CGPoint(x: textRect.minX, y: y), width: textRect.width, attrs: bodyAttrs, in: ctx)
            y += senderSize.height + 24

            // Recipient
            let recipient = letter.office ?? "Office"
            let recipientSize = drawText(recipient, at: CGPoint(x: textRect.minX, y: y), width: textRect.width, attrs: headerAttrs, in: ctx)
            y += recipientSize.height + 40

            // Date
            let dateStr = Date.now.formatted(date: .long, time: .omitted)
            let dateSize = drawText(dateStr, at: CGPoint(x: textRect.minX, y: y), width: textRect.width, attrs: bodyAttrs, in: ctx)
            y += dateSize.height + 24

            // Body
            _ = drawText(draft.germanText, at: CGPoint(x: textRect.minX, y: y), width: textRect.width, attrs: bodyAttrs, in: ctx)
        }
    }

    @discardableResult
    private static func drawText(
        _ text: String,
        at point: CGPoint,
        width: CGFloat,
        attrs: [NSAttributedString.Key: Any],
        in ctx: UIGraphicsPDFRendererContext
    ) -> CGSize {
        let attributed = NSAttributedString(string: text, attributes: attrs)
        let rect = CGRect(x: point.x, y: point.y, width: width, height: .greatestFiniteMagnitude)
        let boundingRect = attributed.boundingRect(with: rect.size, options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
        attributed.draw(in: CGRect(origin: point, size: boundingRect.size))
        return boundingRect.size
    }
}

// MARK: - Mail composer wrapper (UIKit bridge)

struct MailComposerView: UIViewControllerRepresentable {
    let recipient: String
    let body: String
    let onResult: (MFMailComposeResult) -> Void

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let vc = MFMailComposeViewController()
        vc.setToRecipients([recipient])
        vc.setMessageBody(body, isHTML: false)
        vc.mailComposeDelegate = context.coordinator
        return vc
    }

    func updateUIViewController(_ uiViewController: MFMailComposeViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onResult: onResult) }

    class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        let onResult: (MFMailComposeResult) -> Void
        init(onResult: @escaping (MFMailComposeResult) -> Void) { self.onResult = onResult }

        func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
            onResult(result)
            controller.dismiss(animated: true)
        }
    }
}

// MARK: - Share sheet wrapper

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
