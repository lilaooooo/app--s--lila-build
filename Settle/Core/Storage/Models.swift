import SwiftUI

// SPEC.md section 5.
//
// Phase 1: value types, so every screen can render static content before storage exists.
// Phase 2 promotes Case, Document, Letter, Deadline and UserProfile to `@Model` classes
// with the same property names and moves them into SwiftData. The enums and the Codable
// analysis types below stay as they are.

// MARK: - Enums

enum Situation: String, CaseIterable, Codable, Identifiable {
    case permit, euCitizen, employed, freelancer, student, family, jobseeker

    var id: String { rawValue }

    var label: String {
        switch self {
        case .permit: "I need a residence permit"
        case .euCitizen: "I am an EU citizen"
        case .employed: "Employed"
        case .freelancer: "Freelancing"
        case .student: "Studying"
        case .family: "Here with family"
        case .jobseeker: "Looking for work"
        }
    }

    /// Offices likely to write first, used on A7.
    var likelyOffices: [String] {
        switch self {
        case .permit: ["Ausländerbehörde", "Bürgeramt"]
        case .euCitizen: ["Bürgeramt"]
        case .employed: ["Finanzamt", "Krankenkasse"]
        case .freelancer: ["Finanzamt", "Krankenkasse"]
        case .student: ["Krankenkasse", "Bürgeramt"]
        case .family: ["Jugendamt", "Familienkasse"]
        case .jobseeker: ["Agentur für Arbeit"]
        }
    }
}

enum CaseKind: String, CaseIterable, Codable {
    case residencePermit, tax, healthInsurance, housing, broadcastingFee, identity, other

    var label: String {
        switch self {
        case .residencePermit: "Residence permit"
        case .tax: "Tax"
        case .healthInsurance: "Health insurance"
        case .housing: "Housing"
        case .broadcastingFee: "Broadcasting fee"
        case .identity: "Identity"
        case .other: "Other"
        }
    }

    var icon: String {
        switch self {
        case .residencePermit: "person.text.rectangle"
        case .tax: "percent"
        case .healthInsurance: "cross.case"
        case .housing: "house"
        case .broadcastingFee: "antenna.radiowaves.left.and.right"
        case .identity: "person.crop.square"
        case .other: "doc"
        }
    }
}

enum DocumentType: String, CaseIterable, Codable, Identifiable {
    case idDocument, residencePermit, contract, payslip, insurance, certificate, registration, other

    var id: String { rawValue }

    var label: String {
        switch self {
        case .idDocument: "ID or passport"
        case .residencePermit: "Residence permit"
        case .contract: "Contract"
        case .payslip: "Payslip"
        case .insurance: "Insurance"
        case .certificate: "Certificate"
        case .registration: "Registration"
        case .other: "Other"
        }
    }

    var icon: String {
        switch self {
        case .idDocument: "person.crop.rectangle"
        case .residencePermit: "person.text.rectangle"
        case .contract: "doc.text"
        case .payslip: "eurosign"
        case .insurance: "cross.case"
        case .certificate: "rosette"
        case .registration: "mappin.and.ellipse"
        case .other: "doc"
        }
    }
}

enum LetterStatus: String, Codable {
    case new, needsAction, waiting, done

    var label: String {
        switch self {
        case .new: "New"
        case .needsAction: "Action needed"
        case .waiting: "Waiting"
        case .done: "Done"
        }
    }
}

enum RiskLevel: String, Codable {
    case info, actionNeeded, urgent

    var label: String {
        switch self {
        case .info: "Info"
        case .actionNeeded: "Action needed"
        case .urgent: "Urgent"
        }
    }

    var chipKind: StatusChip.Kind {
        switch self {
        case .info: .info
        case .actionNeeded: .actionNeeded
        case .urgent: .urgent
        }
    }
}

enum LockScreenDetail: String, Codable, CaseIterable {
    case officeAndDate, hidden

    var label: String {
        switch self {
        case .officeAndDate: "Office and date"
        case .hidden: "Nothing"
        }
    }
}

enum RequiredDocumentStatus: String, Codable {
    case ready, missing, bringOriginal

    var label: String {
        switch self {
        case .ready: "ready"
        case .missing: "missing"
        case .bringOriginal: "bring the original"
        }
    }

    var icon: String {
        switch self {
        case .ready: "checkmark.circle.fill"
        case .missing: "circle.dashed"
        case .bringOriginal: "exclamationmark.circle"
        }
    }

    var color: Color {
        switch self {
        case .ready: .olive
        case .missing: .action
        case .bringOriginal: .warnText
        }
    }
}

// MARK: - Analysis result, SPEC.md section 7

enum ReplyChannel: Codable, Hashable {
    case email(address: String)
    case portal(url: URL)
    case post

    var handOffNote: String {
        switch self {
        case .email:
            "Nothing is sent until you tap Send in Mail."
        case .portal:
            "Nothing leaves this iPhone. Settle copies the text and opens the portal for you."
        case .post:
            "Settle makes a PDF letter. Nothing is sent until you post or print it."
        }
    }

    var recipientLabel: String {
        switch self {
        case .email(let address): address
        case .portal(let url): url.host() ?? url.absoluteString
        case .post: "By post"
        }
    }
}

struct AnalysisDeadline: Codable, Hashable, Identifiable {
    var title: String
    var date: Date?
    /// The exact phrase from the letter. B4 highlights it in the original.
    var evidence: String

    var id: String { title + evidence }
}

struct ReplyOption: Codable, Hashable, Identifiable {
    var label: String
    var germanText: String
    var translatedText: String
    var channel: ReplyChannel

    var id: String { label }
}

struct AnalysisSource: Codable, Hashable, Identifiable {
    var title: String
    var url: URL

    var id: URL { url }
}

struct LetterAnalysis: Codable, Hashable {
    var office: String
    var officeType: CaseKind
    var risk: RiskLevel
    var headline: String
    var summary: String
    var steps: [String]
    var deadlines: [AnalysisDeadline]
    var replyOptions: [ReplyOption]
    var sources: [AnalysisSource]
    var confidence: Double
    var requiresHumanCheck: Bool
    var isLikelyScam: Bool

    /// B5 shows instead of B4 below this line, SPEC.md section 6 group 2.
    static let confidenceFloor = 0.7

    var needsHumanCheck: Bool {
        requiresHumanCheck || confidence < Self.confidenceFloor
    }
}

struct ReplyDraft: Codable, Hashable {
    var germanText: String
    var translatedText: String
    var attachments: [UUID] = []
    var channel: ReplyChannel
    var approvedOn: Date?
    var sentOn: Date?
}

// MARK: - Stored types

struct RequiredDocument: Identifiable, Hashable {
    var id = UUID()
    var title: String
    var linkedDocumentID: UUID?
    var status: RequiredDocumentStatus
    /// Page count of the linked document, for the live count on C5.
    var pageCount: Int = 0
}

struct Document: Identifiable, Hashable {
    var id = UUID()
    var title: String
    var type: DocumentType
    var pageFiles: [String] = []
    var issuedBy: String?
    var expiresOn: Date?
    var addedOn: Date = .now
    /// Titles of the cases this document is used in. Phase 2 replaces this with the relationship.
    var usedInCaseTitles: [String] = []

    var pageCount: Int { max(pageFiles.count, 1) }
}

struct Letter: Identifiable, Hashable {
    var id = UUID()
    var receivedOn: Date
    var pageFiles: [String] = []
    /// On-device OCR output. Never leaves the device unredacted, SPEC.md P3.
    var recognizedText: String = ""
    var office: String?
    var analysis: LetterAnalysis?
    var status: LetterStatus
    var replyDraft: ReplyDraft?
}

struct Case: Identifiable, Hashable {
    var id = UUID()
    var title: String
    var kind: CaseKind
    var office: String?
    var appointment: Date?
    var requiredDocuments: [RequiredDocument] = []
    var documents: [Document] = []
    var letters: [Letter] = []

    var readyCount: Int { requiredDocuments.filter { $0.status != .missing }.count }
    var missingDocuments: [RequiredDocument] { requiredDocuments.filter { $0.status == .missing } }
}

struct Deadline: Identifiable, Hashable {
    var id = UUID()
    var title: String
    /// nil means the date is not known yet. B8 shows an honest placeholder, SPEC.md section 6.
    var dueOn: Date?
    var confirmedByUser: Bool = false
    var sourceLetterID: UUID?
    var office: String?
    var reminderIDs: [String] = []
    var isClosed: Bool = false

    var daysLeft: Int? {
        guard let dueOn else { return nil }
        return Calendar.current.dateComponents([.day], from: .now, to: dueOn).day
    }
}

struct UserProfile {
    var explanationLanguage: String = "en"
    var city: String = ""
    var arrivalMonth: Date = .now
    var situations: [Situation] = []
    var remindersPush: Bool = true
    var remindersEmail: Bool = false
    /// Stored only in the MVP, no email is sent. SPEC.md section 5.
    var remindersCalendar: Bool = false
    var appLockEnabled: Bool = false
    var includeInDeviceBackup: Bool = false
    var lockScreenDetail: LockScreenDetail = .officeAndDate

    /// Offices likely to write first, A7.
    var likelyOffices: [String] {
        var seen: [String] = []
        for office in situations.flatMap(\.likelyOffices) where !seen.contains(office) {
            seen.append(office)
        }
        return seen
    }
}

/// SPEC.md section 2. Payments are out of scope, so this is always true in the MVP.
enum FeatureFlags {
    static let isPlus = true
}
