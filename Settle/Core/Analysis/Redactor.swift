import Foundation
import os

// SPEC.md P3/P4: The redactor replaces names, addresses, IBANs, tax IDs,
// contribution numbers, case numbers, phone numbers, emails and dates of
// birth with typed placeholders before sending, and restores them on the device.
//
// The placeholder format is [TYPE_N] where N is the occurrence index.
// Example: "Ana Souza" → "[NAME_1]", "DE89 3704 0044 0532 0130 00" → "[IBAN_1]"

private let logger = Logger(subsystem: "app.settle", category: "redactor")

struct Redactor {

    // MARK: - Patterns (German formats)

    /// German IBAN: DE followed by 20 digits, with optional spaces.
    static let ibanPattern = #"DE\d{2}\s?\d{4}\s?\d{4}\s?\d{4}\s?\d{4}\s?\d{2}"#

    /// German tax ID (Steuerliche Identifikationsnummer): exactly 11 digits.
    static let taxIDPattern = #"\b\d{11}\b"#

    /// Rundfunkbeitrag contribution number: 9 digits + 3 digits + 1 digit.
    static let contributionPattern = #"\b\d{9}\s?\d{3}\s?\d{1}\b"#

    /// Case/reference numbers: common formats like "Az.: 12-345/67" or "Geschäftszeichen: ABC-123"
    static let caseNumberPattern = #"(?:Az\.?|Geschäftszeichen|Aktenzeichen|Vorgangsnummer)[:\s]+[\w\-/.]+"#

    /// Phone numbers: German formats +49..., 0xxx..., with spaces/dashes.
    static let phonePattern = #"(?:\+49|0)\s?[\d\s\-/]{6,14}\d"#

    /// Email addresses.
    static let emailPattern = #"[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}"#

    /// Dates of birth: dd.mm.yyyy where the person is plausibly alive.
    static let dateOfBirthPattern = #"\b(?:geboren|geb\.|Geburtsdatum)[:\s]+(\d{2}\.\d{2}\.\d{4})"#

    /// German postal addresses: street + number, PLZ + city pattern.
    static let addressPattern = #"[A-ZÄÖÜ][a-zäöüß]+(?:straße|str\.|weg|gasse|allee|platz|ring|damm|ufer)\s+\d+[a-z]?(?:\s*,?\s*\d{5}\s+[A-ZÄÖÜ][a-zäöüß]+)?"#

    /// Names: capitalized word sequences near "Herr/Frau/Name" markers.
    static let namePattern = #"(?:Herr|Frau|Name|Vorname)[:\s]+([A-ZÄÖÜ][a-zäöüß]+(?:\s+[A-ZÄÖÜ][a-zäöüß]+){0,3})"#

    // MARK: - Redact

    struct RedactionResult {
        var redactedText: String
        var replacements: [String: String] // placeholder → original
    }

    /// Redact PII from OCR text. Returns the cleaned text and a map to restore placeholders.
    static func redact(_ text: String) -> RedactionResult {
        var result = text
        var replacements: [String: String] = [:]
        var counters: [String: Int] = [:]

        func replace(pattern: String, type: String) {
            guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else { return }
            let range = NSRange(result.startIndex..., in: result)
            let matches = regex.matches(in: result, range: range)

            // Process in reverse order to preserve indices
            for match in matches.reversed() {
                guard let swiftRange = Range(match.range, in: result) else { continue }
                let original = String(result[swiftRange])

                let count = (counters[type] ?? 0) + 1
                counters[type] = count
                let placeholder = "[\(type)_\(count)]"

                replacements[placeholder] = original
                result.replaceSubrange(swiftRange, with: placeholder)
            }
        }

        // Order matters: more specific patterns first to avoid partial matches
        replace(pattern: ibanPattern, type: "IBAN")
        replace(pattern: contributionPattern, type: "CONTRIBUTION")
        replace(pattern: caseNumberPattern, type: "CASE_NUMBER")
        replace(pattern: taxIDPattern, type: "TAX_ID")
        replace(pattern: emailPattern, type: "EMAIL")
        replace(pattern: phonePattern, type: "PHONE")
        replace(pattern: dateOfBirthPattern, type: "DOB")
        replace(pattern: addressPattern, type: "ADDRESS")
        replace(pattern: namePattern, type: "NAME")

        logger.info("Redacted \(replacements.count, privacy: .public) items from text")
        return RedactionResult(redactedText: result, replacements: replacements)
    }

    /// Restore placeholders in a text using the replacement map.
    /// Used on the device to fill back real values into reply drafts.
    static func restore(_ text: String, replacements: [String: String]) -> String {
        var result = text
        for (placeholder, original) in replacements {
            result = result.replacingOccurrences(of: placeholder, with: original)
        }
        return result
    }
}
