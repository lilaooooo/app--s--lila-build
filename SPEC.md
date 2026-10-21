# Settle iOS MVP: build spec

Version 1.0 · 21 October 2026 · Owner: Lila Orlenko (design partner)

Settle helps people who moved to Germany understand official letters, meet every deadline, keep every document in one place, and act with their approval. This spec covers the iOS MVP. It is written for Claude Code to build from.

---

## 0. Instructions for Claude Code

- Put this file in the repo root as `SPEC.md`. Create a short `CLAUDE.md` that points to it and lists the build commands.
- Build in the phases in section 13. Stop at the end of each phase, run the checks listed there, and summarize what changed.
- The privacy rules in section 8 are hard requirements. If a task seems to need a change to them, stop and ask. Do not find a workaround.
- Use the sample data in section 12 for every screen. Never call a real AI service until phase 4.
- The design reference is the canvas "Settle: Main Screens" (screen IDs A1 to C5). Match layout, copy and tokens. Where this spec and the canvas differ, this spec wins.
- Prefer Apple frameworks over third-party packages. Add a package only when this spec names it, or after asking.

---

## 1. Goal and success criteria

**Goal:** a newcomer in Germany handles any official letter in under 5 minutes, from photo to an approved next step, and never misses a tracked deadline.

**MVP is done when:**

1. A user completes onboarding in under 3 minutes.
2. A scanned letter produces an explanation, a deadline and a draft reply in under 15 seconds on 4G.
3. Every outgoing action passes through a preview with an explicit approve button.
4. Every document and letter is stored only on the device, encrypted, and deletable in one tap.
5. Local reminders fire 7 days, 2 days and 0 days before each deadline.
6. A user builds an appointment pack PDF from stored documents without anything leaving the phone.

---

## 2. Scope

Three feature groups, matching the three canvas pages.

| Group | Canvas | Purpose |
| --- | --- | --- |
| 1. Onboarding and privacy | A1 to A8 | Promise, privacy model, language, situation, reminders, Face ID, empty home |
| 2. Letters, deadlines, reminders | B1 to B9 | Scan, read, explain, approve a reply, track deadlines, lock-screen reminders |
| 3. Document vault | C1 to C5 | Store documents by case, document detail, add documents, appointment pack |

**Out of scope for the MVP**

- Submitting forms to authority portals on the user's behalf. The MVP hands off (see 6.6).
- Signing with the German eID or ELSTER.
- Android, iPad layouts, Mac.
- Accounts, login, cloud sync, family sharing.
- Human expert review.
- Payments and subscriptions. Add a feature flag `isPlus` that is always `true` in the MVP.

---

## 3. Tech stack

| Area | Choice |
| --- | --- |
| Language and UI | Swift 6, SwiftUI, Xcode 16 or later |
| Minimum OS | iOS 17.0 |
| Architecture | MVVM with `@Observable` view models, one feature folder per group |
| Persistence | SwiftData, store file protected with `FileProtectionType.complete` |
| Files (scans, PDFs) | App container `Application Support/Documents`, written with `.completeFileProtection` |
| Secrets | Keychain, `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` |
| Scanning | VisionKit `VNDocumentCameraViewController` |
| On-device text recognition | Vision `VNRecognizeTextRequest`, languages `de-DE`, `en-US`, accurate mode |
| App lock | LocalAuthentication, Face ID with passcode fallback |
| Reminders | UserNotifications, local notifications only |
| PDF | PDFKit |
| Hand-off | `MFMailComposeViewController`, `ShareLink`, print via `UIPrintInteractionController` |
| Networking | `URLSession` with async/await, one endpoint (section 7) |
| Tests | Swift Testing for logic, XCUITest for the three main flows |

Fonts are bundled: **Instrument Serif** (headlines) and **Geist** (UI text). Both use the SIL Open Font License. Include the license files in the bundle.

---

## 4. Project structure

```
Settle/
  App/                SettleApp.swift, AppRouter, AppLockGate
  DesignSystem/       Tokens.swift, Typography.swift, components (buttons, cards, chips, rows)
  Core/
    Storage/          SwiftData models, ModelContainer setup, FileStore
    Analysis/         AnalysisService protocol, MockAnalysisService, RemoteAnalysisService, Redactor
    Recognition/      OCR wrapper around Vision
    Notifications/    ReminderScheduler
    Security/         AppLock, Keychain, DeleteEverything
    Export/           PackBuilder (PDF), ReplyExporter
  Features/
    Onboarding/       A1 to A8
    Letters/          B1 to B8
    Vault/            C1 to C5
  Resources/          Fonts, Localizable.xcstrings, SampleData/
SettleTests/
SettleUITests/
```

---

## 5. Data model

All models live in SwiftData on the device. No model syncs anywhere.

```swift
@Model final class UserProfile {
    var explanationLanguage: String        // BCP-47, e.g. "pt-BR"
    var city: String
    var arrivalMonth: Date
    var situations: [Situation]            // permit, euCitizen, employed, freelancer, student, family, jobseeker
    var remindersPush: Bool
    var remindersEmail: Bool               // MVP: stored only, no email sending
    var remindersCalendar: Bool
    var appLockEnabled: Bool
    var includeInDeviceBackup: Bool        // default false
    var lockScreenDetail: LockScreenDetail // .officeAndDate (default) or .hidden
}

@Model final class Case {
    var id: UUID
    var title: String                      // "Residence permit"
    var kind: CaseKind                     // residencePermit, tax, healthInsurance, housing, broadcastingFee, identity, other
    var office: String?                    // "Ausländerbehörde Berlin"
    var appointment: Date?
    var requiredDocuments: [RequiredDocument] // checklist items for an appointment
    @Relationship(deleteRule: .cascade) var documents: [Document]
    @Relationship(deleteRule: .cascade) var letters: [Letter]
}

@Model final class Document {
    var id: UUID
    var title: String                      // "Passport"
    var type: DocumentType                 // idDocument, residencePermit, contract, payslip, insurance, certificate, registration, other
    var pageFiles: [String]                // file names in FileStore
    var issuedBy: String?
    var expiresOn: Date?
    var addedOn: Date
    var cases: [Case]
}

@Model final class Letter {
    var id: UUID
    var receivedOn: Date
    var pageFiles: [String]
    var recognizedText: String             // on-device OCR output, never leaves the device unredacted
    var office: String?
    var analysis: LetterAnalysis?          // stored result of section 7
    var status: LetterStatus               // new, needsAction, waiting, done
    var replyDraft: ReplyDraft?
    var parentCase: Case?                  // `case` is a reserved word in Swift
}

@Model final class Deadline {
    var id: UUID
    var title: String
    var dueOn: Date?                       // nil = date not known yet, show honest placeholder
    var confirmedByUser: Bool
    var source: Letter?
    var reminderIDs: [String]              // pending UNNotificationRequest identifiers
    var isClosed: Bool
}

struct ReplyDraft: Codable {
    var germanText: String
    var translatedText: String
    var attachments: [UUID]                // Document ids
    var channel: ReplyChannel              // email(address), portal(url), post
    var approvedOn: Date?
    var sentOn: Date?
}
```

`RequiredDocument` holds `title`, an optional linked `Document`, and `status` (`ready`, `missing`, `bringOriginal`).

---

## 6. Screens and behavior

Each screen lists its canvas ID, what it must do, and acceptance criteria (AC).

### Group 1: Onboarding and privacy

**A1 Welcome.** Olive background, logo, headline "Every official letter, *understood.*" Buttons: Get started, I already have an account (MVP: skips to home with sample data in debug builds only).

**A2 Intro.** Three slides: snap a letter, never miss a deadline, you approve every step. Skip is always visible and goes to A3.

**A3 Privacy.** Three promises with icons:
1. Stored only on this iPhone (P1, P2, P9).
2. Read in the EU, then deleted: text is read on the phone, names and numbers are hidden, only the text goes to the EU server (P3, P4).
3. You hold the key: Face ID and delete everything (P6, P8).

Plus the backup note. "Protect with Face ID" requests biometrics and sets `appLockEnabled = true`. "Not now" leaves it off.

- AC: each promise maps to a rule in section 8. If a rule is not implemented, the screen must not ship.
- AC: denying Face ID permission still continues onboarding, with app lock off.

**A4 Language.** Eight languages: English, Ukrainian, Arabic, Persian, Portuguese, Spanish, Polish, Turkish. Native name first. Note: replies to offices are always in German.

**A5 Situation.** City and arrival month inputs, multi-select chips for situations. Footer: "Stored only on this iPhone."

**A6 Reminders.** Preview of a sample reminder, then switches for push, email and calendar. "Turn on reminders" requests notification permission only now, never earlier.

- AC: the system permission prompt appears after the user taps, not on launch.

**A7 Success.** Summary of choices and the offices likely to write first, based on situations. Primary: Scan your first letter.

**A8 Home, first use.** Empty state with the three letters most newcomers get first. Never a blank screen.

### Group 2: Letters, deadlines, reminders

**B1 Home.** One "action needed" card for the most urgent open item, a list of cases, and the primary button Scan a letter. Tab bar: Home, Documents, Deadlines, Profile.

**B2 Scan.** Opens `VNDocumentCameraViewController`. Also accepts PDF and images from Files and Photos, and the share sheet.

**B3 Reading.** Shows progress steps while it runs:
1. Text read (on-device OCR).
2. Sender found.
3. Finding deadlines.
4. Writing your explanation in the chosen language.

Footer: "Read on an EU server, deleted after. Never used to train AI."

- AC: OCR runs fully on the device. Only redacted text goes to the server (section 8).
- AC: cancel stops the request and discards the result.

**B4 Explanation.** Office chip, risk chip (Info, Action needed, Urgent), plain-language headline, deadline block, "What it says", numbered steps, source line with confidence, "Something looks wrong?" link. Buttons: Remind me, Prepare reply.

- AC: the user confirms or edits the deadline before it is saved.
- AC: every explanation shows at least one official source URL from the analysis.

**B5 Low confidence.** Shown when `confidence < 0.7` or `requiresHumanCheck == true`, or when OCR quality is poor. Shows what Settle could read and three options: retake photo, ask the office (draft a German question), adviser review (disabled, "Coming soon").

- AC: no explanation, no deadline and no reply draft is shown as fact in this state.

**B6 Approve the reply.** German draft with a toggle to the user's language, recipient, attachment from the vault, and a note that nothing leaves without approval. Buttons: Approve and send, Edit reply.

**B7 Reply sent.** Receipt: recipient, time, closed deadline, copy saved in the case.

**B8 Deadlines.** Upcoming deadlines, the next reminder for each, and an honest placeholder for dates not yet known. "Add all to my calendar" uses EventKit with write-only access.

**B9 Lock-screen reminders.** Reference for notification content (section 9).

### 6.6 How "Approve and send" works in the MVP

Settle cannot submit to authority portals in the MVP. After approval, it hands off by channel:

| Channel | What happens |
| --- | --- |
| `email` | Opens the Mail composer with recipient, German text and attachments filled in. The user taps Send in Mail. |
| `portal` | Copies the German text, opens the portal URL in Safari, and shows a checklist of what to paste where. |
| `post` | Creates a PDF letter with sender and recipient blocks, then opens print and share options. |

- AC: `sentOn` is set only after the Mail composer reports `.sent`, or after the user confirms "I sent it" for portal and post.
- AC: the hand-off note on B6 matches the channel. The canvas shows the `portal` version.

### Group 3: Document vault

**C1 Documents.** Badge "On this iPhone · encrypted". Search across titles, types, offices and OCR text, all on the device. Cases as a 2-column grid with status chips. Recently added list. Add button.

**C2 Case detail (residence permit example).** Appointment card with date and progress "4 of 5 ready". Checklist "Bring to your appointment" with ready and missing items. A missing item links to C4. Timeline of letters in the case. Primary: Prepare appointment pack.

**C3 Document detail.** Page preview, title, type, added date, issued by, expiry, reminder rule, "Used in" case chips. Buttons: Share, Add to pack. Footer: "Stored only on this iPhone."

- AC: an expiry date schedules a reminder 6 months before, editable.

**C4 Add a document.** Sources: Scan, From Files, Photos. Type chips, case picker (existing case or new case). Settle reads the expiry date and other details with on-device OCR and the user checks them before saving. Primary: Save to this iPhone.

- AC: adding a document makes no network call.

**C5 Appointment pack.** Warning when a required document is missing, with a link to draft a request. Checklist of included documents in the office's order, with a live page count. Buttons: Print checklist, Create PDF.

- AC: the PDF is built with PDFKit on the device and shared through the share sheet. No upload.

---

## 7. Analysis service contract

The app talks to one endpoint through the `AnalysisService` protocol. Build `MockAnalysisService` first. It returns the fixtures in section 12 after a 1.5 second delay.

```
POST https://api.settle.example/v1/analyze
Content-Type: application/json
```

Request:

```json
{
  "requestId": "uuid",
  "text": "redacted OCR text, see section 8",
  "ocrConfidence": 0.93,
  "explanationLanguage": "pt-BR",
  "context": {
    "city": "Berlin",
    "situations": ["permit", "employed"],
    "knownOffices": ["Ausländerbehörde Berlin", "Beitragsservice"]
  }
}
```

Response:

```json
{
  "office": "Beitragsservice",
  "officeType": "broadcastingFee",
  "risk": "actionNeeded",
  "headline": "Your flat is not registered for the broadcasting fee yet",
  "summary": "Every household in Germany pays one broadcasting fee...",
  "steps": ["If your partner already pays, reply with their contribution number.", "If nobody pays yet, register the flat."],
  "deadlines": [{ "title": "Reply to the Beitragsservice", "date": "2026-11-06", "evidence": "bis zum 06.11.2026" }],
  "replyOptions": [
    { "label": "Partner already pays", "germanText": "...", "translatedText": "...", "channel": { "type": "portal", "url": "https://www.rundfunkbeitrag.de" } }
  ],
  "sources": [{ "title": "Registering a household", "url": "https://www.rundfunkbeitrag.de" }],
  "confidence": 0.91,
  "requiresHumanCheck": false,
  "isLikelyScam": false
}
```

Rules:

- Every deadline carries the exact `evidence` phrase from the letter. The app highlights it in the original.
- Placeholders such as `[IBAN_1]` in `germanText` are filled back in on the device (section 8).
- Timeout 20 seconds, one retry. On failure show B5 with a retry option.

**Server requirements (built outside this repo):** a stateless EU-hosted function that forwards to an LLM provider with an EU region and zero data retention in writing. No request or response bodies in logs. Delete everything after the response returns.

---

## 8. Privacy and security rules

These rules back the promises on A3. Each one needs a test.

| ID | Rule | Test |
| --- | --- | --- |
| P1 | Letters, documents, profile and history are stored only on the device. | No network call carries file data, profile fields or the SwiftData store. |
| P2 | Files and store use complete file protection. | Unit test checks file protection attributes. |
| P3 | Only redacted text goes to the analysis endpoint. Never images or PDFs. | Request body inspection test against fixtures. |
| P4 | The redactor replaces names, addresses, IBANs, tax IDs (11 digits), contribution numbers, case numbers, phone numbers, emails and dates of birth with typed placeholders before sending, and restores them on the device. | Unit tests for each pattern, German formats. |
| P5 | No analytics or crash reporting SDKs in the MVP. Use OSLog with private interpolation only. | Dependency list review. |
| P6 | App lock: Face ID on launch and after 60 seconds in the background. The app switcher shows a blurred cover. | UI test. |
| P7 | Lock-screen notifications show the office and date only, or nothing when `lockScreenDetail == .hidden`. Never letter content, amounts or numbers. | Unit test on notification content builder. |
| P8 | "Delete everything" removes the store, all files, Keychain items and pending notifications, then returns to A1. | UI test. |
| P9 | Device backup is off by default (`isExcludedFromBackup` on store and files). The Settings toggle explains that iCloud backups are end-to-end encrypted only with Advanced Data Protection turned on. | Unit test on resource values. |
| P10 | Every AI-written screen shows "Explained by AI" or "Drafted by AI", per EU AI Act transparency. | Snapshot review. |

If any rule cannot be met, the matching promise on A3 changes before release.

---

## 9. Reminders

- All reminders are local notifications scheduled on the device. No push server.
- For each confirmed deadline, schedule three reminders: 7 days before at 09:00, 2 days before at 09:00, on the day at 08:00.
- For document expiry, schedule one reminder 6 months before.
- Closing a deadline cancels its pending reminders.
- Content with `.officeAndDate`: title "2 days left to reply to the Beitragsservice", body "Your reply is drafted. Tap to review and approve."
- Tapping a reminder opens the related screen after app lock.
- iOS allows 64 pending local notifications. Keep the nearest 60 and reschedule on each launch.

---

## 10. Design system

Match the canvas tokens exactly.

| Token | Value | Use |
| --- | --- | --- |
| `ground` | #F2EFE5 | Screen background |
| `card` | #FDFBF5 | Cards, sheets, tab bar |
| `border` | #E3DCC9 | Card borders |
| `divider` | #EAE4D5 | Row dividers |
| `chip` | #E6E0CE | Chips, icon tiles |
| `ink` | #2B2927 | Primary text |
| `muted` | #6B6662 | Secondary text |
| `olive` | #62654E | Primary buttons, welcome screen, success |
| `action` | #A34A2C | Action needed accents |
| `actionTint` / `actionText` | #F1DDD2 / #8A3B22 | Action chips |
| `okTint` / `okText` | #E6E7DA / #4A4D38 | Success and storage badges |
| `warnTint` / `warnText` | #FBEBC8 / #6B4A00 | Low-confidence state |

- Headlines: Instrument Serif Regular, 30 to 52 pt. One italic word for emphasis on key screens.
- UI text: Geist 400, 500, 600. Body 15 pt, secondary 13 pt.
- Radius: buttons 12, cards 20, chips fully rounded.
- Touch targets at least 44 by 44 pt.
- Support Dynamic Type up to accessibility sizes. Layouts scroll instead of clipping.

Components to build first: `PrimaryButton`, `SecondaryButton`, `Card`, `ListRow`, `Chip`, `StatusChip`, `SectionHeader`, `ProgressSteps`, `ChecklistRow`, `TabBar`.

---

## 11. Localization and accessibility

- UI strings in English for the MVP, in a String Catalog ready for the other seven languages.
- Explanations arrive in the chosen language from the API. Support right-to-left layout for Arabic and Persian on explanation screens.
- German reply text always shows with a translation toggle.
- VoiceOver labels on every icon button. Chips and checklists expose their selected state.
- Contrast at least 4.5:1 for text, using the tokens above.

---

## 12. Sample data and fixtures

Ship these in `Resources/SampleData/` for previews, tests and the mock service. All names and numbers are fictional.

- Profile: Ana, Berlin, arrived June 2026, permit and employed, English.
- Case "Residence permit": Ausländerbehörde Berlin, EU Blue Card, appointment 20 Nov 2026 09:30. Required: passport, biometric photo, employment contract, Meldebescheinigung, proof of health insurance (missing).
- Case "Broadcasting fee": one letter from the Beitragsservice, reply due 6 Nov 2026, two reply options.
- Case "Tax": one letter with the tax ID notice, no action.
- Documents: passport (Brazil, expires 14 Mar 2031), employment contract (12 pages), Meldebescheinigung.
- Low-confidence fixture: a blurred Ausländerbehörde letter with `confidence: 0.42`.

---

## 13. Build order

| Phase | Build | Check before moving on |
| --- | --- | --- |
| 1 | Project setup, design system, fonts, tab bar, sample data, navigation for all screens with static content | All 22 screens reachable in the simulator |
| 2 | SwiftData models, FileStore with protection, app lock, delete everything, onboarding A1 to A8 saving to the profile | P2, P6, P8, P9 tests pass |
| 3 | Vault C1 to C5: add documents with scanning and on-device OCR, cases, checklist, PackBuilder PDF | C4 and C5 make no network calls; PDF opens in the share sheet |
| 4 | Letters B1 to B8 with MockAnalysisService, then Redactor, then RemoteAnalysisService behind a debug switch | P3, P4 tests pass; B5 shows for low-confidence fixture |
| 5 | Reminders, notification content, calendar export, hand-off channels for approve and send | P7 test passes; reminders fire in the simulator |
| 6 | Accessibility pass, Dynamic Type, VoiceOver, RTL check, UI tests for the three main flows | XCUITests green for onboarding, letter to sent, document to pack |

---

## 14. Open questions

- Which LLM provider and EU region, and is zero data retention confirmed in writing?
- Does drafting replies count as a legal service under the German Legal Services Act (Rechtsdienstleistungsgesetz)? Get a legal opinion before public launch.
- Which offices accept email for the most common replies? This decides how often the `email` channel works.
- Should the appointment checklist per office come from a curated list or from the analysis service?
- Is "Settle" free to register as a trademark in Germany and the EU?
