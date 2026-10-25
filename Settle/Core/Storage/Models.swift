import SwiftUI
import SwiftData

// SPEC.md section 5.
//
// Phase 2: stored types are now SwiftData @Model classes. Enums and Codable
// analysis structs remain value types (stored as transformable attributes).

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

// MARK: - Analysis result, SPEC.md section 7 (Codable value types)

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

struct RequiredDocument: Codable, Identifiable, Hashable {
    var id = UUID()
    var title: String
    var linkedDocumentID: UUID?
    var status: RequiredDocumentStatus
    var pageCount: Int = 0
}

// MARK: - SwiftData models

@Model
final class UserProfile {
    var name: String = ""
    var explanationLanguage: String = "en"
    var city: String = ""
    var arrivalMonth: Date = Date.now
    var situations: [Situation] = []
    var remindersPush: Bool = true
    var remindersEmail: Bool = false
    var remindersCalendar: Bool = false
    var appLockEnabled: Bool = false
    var includeInDeviceBackup: Bool = false
    var lockScreenDetail: LockScreenDetail = LockScreenDetail.officeAndDate

    init(
        name: String = "",
        explanationLanguage: String = "en",
        city: String = "",
        arrivalMonth: Date = .now,
        situations: [Situation] = [],
        remindersPush: Bool = true,
        remindersEmail: Bool = false,
        remindersCalendar: Bool = false,
        appLockEnabled: Bool = false,
        includeInDeviceBackup: Bool = false,
        lockScreenDetail: LockScreenDetail = .officeAndDate
    ) {
        self.name = name
        self.explanationLanguage = explanationLanguage
        self.city = city
        self.arrivalMonth = arrivalMonth
        self.situations = situations
        self.remindersPush = remindersPush
        self.remindersEmail = remindersEmail
        self.remindersCalendar = remindersCalendar
        self.appLockEnabled = appLockEnabled
        self.includeInDeviceBackup = includeInDeviceBackup
        self.lockScreenDetail = lockScreenDetail
    }

    var likelyOffices: [String] {
        var seen: [String] = []
        for office in situations.flatMap(\.likelyOffices) where !seen.contains(office) {
            seen.append(office)
        }
        return seen
    }
}

@Model
final class SettleCase {
    // Renamed from `Case` to avoid the Swift reserved word in contexts
    // where backticks are cumbersome. Screens still use the name "case" in UI copy.
    var id: UUID = UUID()
    var title: String = ""
    var kind: CaseKind = CaseKind.other
    var office: String?
    var appointment: Date?
    var requiredDocuments: [RequiredDocument] = []
    @Relationship(deleteRule: .cascade, inverse: \Document.parentCase)
    var documents: [Document] = []
    @Relationship(deleteRule: .cascade, inverse: \Letter.parentCase)
    var letters: [Letter] = []

    init(
        title: String,
        kind: CaseKind,
        office: String? = nil,
        appointment: Date? = nil,
        requiredDocuments: [RequiredDocument] = [],
        documents: [Document] = [],
        letters: [Letter] = []
    ) {
        self.id = UUID()
        self.title = title
        self.kind = kind
        self.office = office
        self.appointment = appointment
        self.requiredDocuments = requiredDocuments
        self.documents = documents
        self.letters = letters
    }

    var readyCount: Int { requiredDocuments.filter { $0.status != .missing }.count }
    var missingDocuments: [RequiredDocument] { requiredDocuments.filter { $0.status == .missing } }
}

@Model
final class Document {
    var id: UUID = UUID()
    var title: String = ""
    var type: DocumentType = DocumentType.other
    var pageFiles: [String] = []
    var issuedBy: String?
    var expiresOn: Date?
    var addedOn: Date = Date.now
    var parentCase: SettleCase?

    init(
        title: String,
        type: DocumentType,
        pageFiles: [String] = [],
        issuedBy: String? = nil,
        expiresOn: Date? = nil,
        addedOn: Date = .now
    ) {
        self.id = UUID()
        self.title = title
        self.type = type
        self.pageFiles = pageFiles
        self.issuedBy = issuedBy
        self.expiresOn = expiresOn
        self.addedOn = addedOn
    }

    var pageCount: Int { max(pageFiles.count, 1) }

    /// Convenience for screens that show "Used in" chips.
    var usedInCaseTitles: [String] {
        if let c = parentCase { [c.title] } else { [] }
    }
}

@Model
final class Letter {
    var id: UUID = UUID()
    var receivedOn: Date = Date.now
    var pageFiles: [String] = []
    /// On-device OCR output. Never leaves the device unredacted, SPEC.md P3.
    var recognizedText: String = ""
    var office: String?
    var analysis: LetterAnalysis?
    var status: LetterStatus = LetterStatus.new
    var replyDraft: ReplyDraft?
    var parentCase: SettleCase?

    init(
        receivedOn: Date,
        pageFiles: [String] = [],
        recognizedText: String = "",
        office: String? = nil,
        analysis: LetterAnalysis? = nil,
        status: LetterStatus = .new,
        replyDraft: ReplyDraft? = nil
    ) {
        self.id = UUID()
        self.receivedOn = receivedOn
        self.pageFiles = pageFiles
        self.recognizedText = recognizedText
        self.office = office
        self.analysis = analysis
        self.status = status
        self.replyDraft = replyDraft
    }
}

@Model
final class Deadline {
    var id: UUID = UUID()
    var title: String = ""
    var dueOn: Date?
    var confirmedByUser: Bool = false
    var sourceLetterID: UUID?
    var office: String?
    var reminderIDs: [String] = []
    var isClosed: Bool = false

    init(
        title: String,
        dueOn: Date? = nil,
        confirmedByUser: Bool = false,
        sourceLetterID: UUID? = nil,
        office: String? = nil
    ) {
        self.id = UUID()
        self.title = title
        self.dueOn = dueOn
        self.confirmedByUser = confirmedByUser
        self.sourceLetterID = sourceLetterID
        self.office = office
    }

    var daysLeft: Int? {
        guard let dueOn else { return nil }
        return Calendar.current.dateComponents([.day], from: .now, to: dueOn).day
    }
}

/// SPEC.md section 2. Payments are out of scope, so this is always true in the MVP.
enum FeatureFlags {
    static let isPlus = true
}
