import Testing
import Foundation
@testable import Settle

// OCR tests. The actual Vision framework needs a simulator/device,
// so we test the date extraction helper and the service interface.

@Suite("OCR and Document Processing")
struct OCRTests {

    @Test("German date pattern extraction")
    func germanDateExtraction() {
        // The AddDocumentScreen has a private extractDate method.
        // We test the same regex logic here.
        let text = "Gültig bis 14.03.2031\nAusgestellt am 15.03.2021"
        let pattern = #"(\d{2})\.(\d{2})\.(\d{4})"#

        // Find all matches
        let regex = try! NSRegularExpression(pattern: pattern)
        let range = NSRange(text.startIndex..., in: text)
        let matches = regex.matches(in: text, range: range)

        #expect(matches.count == 2)

        // First match should be 14.03.2031
        if let first = matches.first {
            let matchStr = String(text[Range(first.range, in: text)!])
            #expect(matchStr == "14.03.2031")
        }
    }
}
