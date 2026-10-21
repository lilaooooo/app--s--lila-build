import Foundation

// SPEC.md section 12. All names and numbers are fictional.

enum SampleData {

    // MARK: - Profile

    static let profile = UserProfile(
        explanationLanguage: "en",
        city: "Berlin",
        arrivalMonth: date(2026, 6, 1),
        situations: [.permit, .employed],
        remindersPush: true,
        remindersEmail: false,
        remindersCalendar: false,
        appLockEnabled: true,
        includeInDeviceBackup: false,
        lockScreenDetail: .officeAndDate
    )

    // MARK: - Documents

    static let passport = Document(
        title: "Passport",
        type: .idDocument,
        pageFiles: ["passport_p1.jpg"],
        issuedBy: "Brazil",
        expiresOn: date(2031, 3, 14),
        addedOn: date(2026, 9, 3),
        usedInCaseTitles: ["Residence permit"]
    )

    static let employmentContract = Document(
        title: "Employment contract",
        type: .contract,
        pageFiles: (1...12).map { "contract_p\($0).jpg" },
        issuedBy: "TechCo Berlin GmbH",
        addedOn: date(2026, 9, 3),
        usedInCaseTitles: ["Residence permit"]
    )

    static let meldebescheinigung = Document(
        title: "Meldebescheinigung",
        type: .registration,
        pageFiles: ["melde_p1.jpg"],
        issuedBy: "Bürgeramt Berlin-Mitte",
        addedOn: date(2026, 9, 10),
        usedInCaseTitles: ["Residence permit"]
    )

    static let biometricPhoto = Document(
        title: "Biometric photo",
        type: .idDocument,
        pageFiles: ["bio_photo.jpg"],
        addedOn: date(2026, 10, 1),
        usedInCaseTitles: ["Residence permit"]
    )

    static var allDocuments: [Document] {
        [passport, employmentContract, meldebescheinigung, biometricPhoto]
    }

    // MARK: - Cases

    static let residencePermitCase = Case(
        title: "Residence permit",
        kind: .residencePermit,
        office: "Ausländerbehörde Berlin",
        appointment: date(2026, 11, 20, hour: 9, minute: 30),
        requiredDocuments: [
            RequiredDocument(title: "Passport", linkedDocumentID: passport.id, status: .ready, pageCount: 1),
            RequiredDocument(title: "Biometric photo", linkedDocumentID: biometricPhoto.id, status: .ready, pageCount: 1),
            RequiredDocument(title: "Employment contract", linkedDocumentID: employmentContract.id, status: .ready, pageCount: 12),
            RequiredDocument(title: "Meldebescheinigung", linkedDocumentID: meldebescheinigung.id, status: .ready, pageCount: 1),
            RequiredDocument(title: "Proof of health insurance", status: .missing),
        ],
        documents: [passport, employmentContract, meldebescheinigung, biometricPhoto],
        letters: []
    )

    static let broadcastingFeeCase: Case = {
        let letter = broadcastingFeeLetter
        return Case(
            title: "Broadcasting fee",
            kind: .broadcastingFee,
            office: "Beitragsservice",
            documents: [],
            letters: [letter]
        )
    }()

    static let taxCase: Case = {
        let letter = taxIDLetter
        return Case(
            title: "Tax",
            kind: .tax,
            office: "Finanzamt Berlin-Mitte",
            documents: [],
            letters: [letter]
        )
    }()

    static var allCases: [Case] {
        [residencePermitCase, broadcastingFeeCase, taxCase]
    }

    // MARK: - Letters

    static let broadcastingFeeLetter = Letter(
        receivedOn: date(2026, 10, 12),
        recognizedText: """
        Beitragsservice von ARD, ZDF und Deutschlandradio
        50656 Köln

        Sehr geehrte Frau [NAME_1],

        für Ihre Wohnung in der [ADDRESS_1] liegt uns bisher keine Anmeldung
        zum Rundfunkbeitrag vor.

        Jeder Haushalt in Deutschland ist verpflichtet, den Rundfunkbeitrag zu
        zahlen. Bitte melden Sie Ihre Wohnung bis zum 06.11.2026 an oder teilen
        Sie uns die Beitragsnummer der Person mit, die bereits für Ihre Wohnung
        zahlt.

        Der monatliche Beitrag beträgt 18,36 Euro.

        Mit freundlichen Grüßen
        Beitragsservice
        """,
        office: "Beitragsservice",
        analysis: broadcastingFeeAnalysis,
        status: .needsAction,
        replyDraft: ReplyDraft(
            germanText: """
            Sehr geehrte Damen und Herren,

            hiermit teile ich Ihnen mit, dass für meine Wohnung in der [ADDRESS_1] \
            noch keine Anmeldung vorliegt. Ich möchte meine Wohnung hiermit anmelden.

            Bitte senden Sie mir die Zahlungsinformationen zu.

            Mit freundlichen Grüßen
            [NAME_1]
            """,
            translatedText: """
            Dear Sir or Madam,

            I would like to inform you that my flat at [ADDRESS_1] has not been \
            registered yet. I would like to register it now.

            Please send me the payment details.

            Best regards,
            [NAME_1]
            """,
            channel: .portal(url: URL(string: "https://www.rundfunkbeitrag.de")!)
        )
    )

    static let broadcastingFeeAnalysis = LetterAnalysis(
        office: "Beitragsservice",
        officeType: .broadcastingFee,
        risk: .actionNeeded,
        headline: "Your flat is not registered for the broadcasting fee yet",
        summary: "Every household in Germany pays one broadcasting fee (Rundfunkbeitrag), currently €18.36 per month. This letter asks you to register your flat or share the contribution number of someone who already pays for it.",
        steps: [
            "If your partner already pays, reply with their contribution number.",
            "If nobody pays yet, register the flat on the Rundfunkbeitrag website or by post.",
        ],
        deadlines: [
            AnalysisDeadline(title: "Reply to the Beitragsservice", date: date(2026, 11, 6), evidence: "bis zum 06.11.2026"),
        ],
        replyOptions: [
            ReplyOption(
                label: "Partner already pays",
                germanText: "Sehr geehrte Damen und Herren,\n\nfür meine Wohnung in der [ADDRESS_1] zahlt bereits mein Partner / meine Partnerin unter der Beitragsnummer [CONTRIBUTION_1].\n\nMit freundlichen Grüßen\n[NAME_1]",
                translatedText: "Dear Sir or Madam,\n\nMy partner already pays the broadcasting fee for our flat at [ADDRESS_1] under contribution number [CONTRIBUTION_1].\n\nBest regards,\n[NAME_1]",
                channel: .portal(url: URL(string: "https://www.rundfunkbeitrag.de")!)
            ),
            ReplyOption(
                label: "Register the flat",
                germanText: "Sehr geehrte Damen und Herren,\n\nhiermit möchte ich meine Wohnung in der [ADDRESS_1] zum Rundfunkbeitrag anmelden.\n\nMit freundlichen Grüßen\n[NAME_1]",
                translatedText: "Dear Sir or Madam,\n\nI would like to register my flat at [ADDRESS_1] for the broadcasting fee.\n\nBest regards,\n[NAME_1]",
                channel: .portal(url: URL(string: "https://www.rundfunkbeitrag.de")!)
            ),
        ],
        sources: [
            AnalysisSource(title: "Registering a household", url: URL(string: "https://www.rundfunkbeitrag.de")!),
        ],
        confidence: 0.91,
        requiresHumanCheck: false,
        isLikelyScam: false
    )

    static let taxIDLetter = Letter(
        receivedOn: date(2026, 10, 5),
        recognizedText: """
        Bundeszentralamt für Steuern
        53221 Bonn

        Sehr geehrte Frau [NAME_1],

        hiermit teilen wir Ihnen Ihre steuerliche Identifikationsnummer mit:
        [TAX_ID_1]

        Bitte bewahren Sie dieses Schreiben sorgfältig auf. Sie benötigen Ihre
        Identifikationsnummer für Ihre Steuererklärung und bei jeder
        Kontaktaufnahme mit dem Finanzamt.

        Mit freundlichen Grüßen
        Bundeszentralamt für Steuern
        """,
        office: "Bundeszentralamt für Steuern",
        analysis: taxIDAnalysis,
        status: .done
    )

    static let taxIDAnalysis = LetterAnalysis(
        office: "Bundeszentralamt für Steuern",
        officeType: .tax,
        risk: .info,
        headline: "You received your tax ID (Steuerliche Identifikationsnummer)",
        summary: "This letter tells you your personal tax ID. Every person registered in Germany receives one. Keep this letter safe — you will need the number for tax returns and when talking to the Finanzamt.",
        steps: [
            "Save this document in your vault so you always have it when you need it.",
        ],
        deadlines: [],
        replyOptions: [],
        sources: [
            AnalysisSource(title: "About the tax ID", url: URL(string: "https://www.bzst.de/DE/Privatpersonen/SteuerlicheIdentifikationsnummer/steuerlicheidentifikationsnummer_node.html")!),
        ],
        confidence: 0.95,
        requiresHumanCheck: false,
        isLikelyScam: false
    )

    // MARK: - Low-confidence fixture

    static let lowConfidenceLetter = Letter(
        receivedOn: date(2026, 10, 18),
        recognizedText: "Auslä derbe örde B rlin\n\nSehr g ehrte Fr u ...\n\n[garbled OCR from blurred photo]",
        office: nil,
        analysis: LetterAnalysis(
            office: "Ausländerbehörde Berlin",
            officeType: .residencePermit,
            risk: .actionNeeded,
            headline: "",
            summary: "",
            steps: [],
            deadlines: [],
            replyOptions: [],
            sources: [],
            confidence: 0.42,
            requiresHumanCheck: true,
            isLikelyScam: false
        ),
        status: .new
    )

    // MARK: - Deadlines

    static var allDeadlines: [Deadline] {
        [
            Deadline(
                title: "Reply to the Beitragsservice",
                dueOn: date(2026, 11, 6),
                confirmedByUser: true,
                sourceLetterID: broadcastingFeeLetter.id,
                office: "Beitragsservice"
            ),
            Deadline(
                title: "Ausländerbehörde appointment",
                dueOn: date(2026, 11, 20),
                confirmedByUser: true,
                office: "Ausländerbehörde Berlin"
            ),
            Deadline(
                title: "Health insurance proof",
                dueOn: nil,
                confirmedByUser: false,
                office: "Ausländerbehörde Berlin"
            ),
        ]
    }

    /// Letters newcomers most commonly get first, shown on A8 (empty state).
    static let commonFirstLetters = [
        (office: "Beitragsservice", about: "Broadcasting fee registration"),
        (office: "Bundeszentralamt für Steuern", about: "Your tax ID"),
        (office: "Bürgeramt / Ausländerbehörde", about: "Appointment confirmation"),
    ]

    // MARK: - Helpers

    private static func date(_ y: Int, _ m: Int, _ d: Int, hour: Int = 0, minute: Int = 0) -> Date {
        var c = DateComponents()
        c.year = y; c.month = m; c.day = d; c.hour = hour; c.minute = minute
        c.timeZone = TimeZone(identifier: "Europe/Berlin")
        return Calendar.current.date(from: c) ?? .now
    }
}
