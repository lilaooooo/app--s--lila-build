import SwiftUI
import SwiftData
import MessageUI

/// Root view. Shows onboarding → app lock gate → main tabs.
struct ContentView: View {
    let appLock: AppLock

    @Environment(\.modelContext) private var context
    @Query private var profiles: [UserProfile]
    @Query private var cases: [SettleCase]
    @Query(sort: \Deadline.dueOn) private var deadlines: [Deadline]
    @Query(sort: \Document.addedOn, order: .reverse) private var documents: [Document]

    private var profile: UserProfile? { profiles.first }
    private var hasCompletedOnboarding: Bool { profile != nil }

    @State private var router = AppRouter()
    @State private var letterFlow = LetterFlowViewModel()
    @State private var showDeleteConfirmation = false
    @State private var showMailComposer = false
    @State private var mailRecipient = ""
    @State private var mailBody = ""
    @State private var showShareSheet = false
    @State private var postPDFData = Data()

    var body: some View {
        if hasCompletedOnboarding {
            AppLockGate(appLock: appLock, isEnabled: profile?.appLockEnabled ?? false) {
                mainTabs
            }
        } else {
            OnboardingFlow { newProfile in
                saveProfile(newProfile)
                router.hasCompletedOnboarding = true
                #if DEBUG
                if cases.isEmpty {
                    SampleData.insertAll(into: context)
                }
                #endif
            }
        }
    }

    // MARK: - Save onboarding

    private func saveProfile(_ incoming: UserProfile) {
        context.insert(incoming)
        try? context.save()
    }

    // MARK: - Main tabs

    private var mainTabs: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $router.selectedTab) {
                NavigationStack(path: $router.homePath) {
                    HomeScreen(
                        name: profile?.name ?? "",
                        cases: cases,
                        deadlines: deadlines,
                        onScan: { router.navigate(to: .scan) },
                        onCaseSelected: { router.navigate(to: .caseDetail(caseID: $0.id)) },
                        onLetterSelected: { _ in }
                    )
                    .navigationDestination(for: AppRoute.self) { route in
                        routeView(route)
                    }
                }
                .tag(AppTab.home)

                NavigationStack(path: $router.documentsPath) {
                    DocumentsScreen(
                        cases: cases,
                        documents: documents,
                        letters: cases.flatMap(\.letters).sorted { $0.receivedOn > $1.receivedOn },
                        onLetterSelected: { router.documentsPath.append(AppRoute.explanation(letterID: $0.id)) },
                        onCaseSelected: { router.navigate(to: .folder(caseID: $0.id)) },
                        onDocumentSelected: { router.navigate(to: .documentDetail(documentID: $0.id)) },
                        onAdd: { router.navigate(to: .addDocument) }
                    )
                    .navigationDestination(for: AppRoute.self) { route in
                        routeView(route)
                    }
                }
                .tag(AppTab.documents)

                NavigationStack(path: $router.deadlinesPath) {
                    DeadlinesScreen(
                        deadlines: deadlines,
                        onAddToCalendar: { addDeadlinesToCalendar() },
                        onSelect: { d in
                            if let c = cases.first(where: { $0.office != nil && $0.office == d.office }) {
                                router.deadlinesPath.append(AppRoute.caseDetail(caseID: c.id))
                            }
                        }
                    )
                    .navigationDestination(for: AppRoute.self) { route in
                        routeView(route)
                    }
                }
                .tag(AppTab.deadlines)

                NavigationStack(path: $router.profilePath) {
                    if let profile {
                        ProfileScreen(profile: profile, onDeleteEverything: {
                            showDeleteConfirmation = true
                        })
                    }
                }
                .tag(AppTab.profile)
            }
            .tabViewStyle(.automatic)
            .toolbar(.hidden, for: .tabBar)

            TabBar(
                selection: $router.selectedTab,
                deadlineBadge: deadlines.filter { !$0.isClosed && $0.dueOn != nil }.count
            )
        }
        .alert("Delete everything?", isPresented: $showDeleteConfirmation) {
            Button("Delete everything", role: .destructive) {
                Task {
                    let container = context.container
                    await DeleteEverything.execute(container: container)
                    appLock.lock()
                    router = AppRouter()
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This removes all your letters, documents, and personal data from this iPhone. This cannot be undone.")
        }
        .sheet(isPresented: $showMailComposer) {
            if MFMailComposeViewController.canSendMail() {
                MailComposerView(recipient: mailRecipient, body: mailBody) { result in
                    showMailComposer = false
                }
            }
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [postPDFData])
        }
    }

    // MARK: - Route resolver

    @ViewBuilder
    private func routeView(_ route: AppRoute) -> some View {
        switch route {
        case .scan:
            ScanScreen(
                onDismiss: { router.popToRoot() },
                onScanned: { pageFiles, ocrText, confidence in
                    guard let profile else { return }
                    letterFlow.processScannedPages(
                        pageFiles,
                        ocrText: ocrText,
                        ocrConfidence: confidence,
                        profile: profile,
                        context: context
                    )
                    router.navigate(to: .reading)
                }
            )
        case .reading:
            ReadingScreen(
                viewModel: letterFlow,
                onCancel: { router.popToRoot() },
                onDone: { letterID, lowConfidence in
                    if lowConfidence {
                        router.navigate(to: .lowConfidence(letterID: letterID))
                    } else {
                        router.navigate(to: .explanation(letterID: letterID))
                    }
                }
            )
        case .explanation(let id):
            if let letter = findLetter(id) {
                ExplanationScreen(
                    letter: letter,
                    onRemindMe: { deadline in
                        scheduleDeadlineReminder(deadline, from: letter)
                    },
                    onPrepareReply: { router.navigate(to: .approveReply(letterID: id)) },
                    onSetStatus: { setLetterStatus(letter, $0) }
                )
            }
        case .lowConfidence(let id):
            if let letter = findLetter(id) {
                LowConfidenceScreen(
                    letter: letter,
                    onRetakePhoto: { router.navigate(to: .scan) }
                )
            }
        case .approveReply(let id):
            if let letter = findLetter(id), let draft = letter.replyDraft {
                ApproveReplyScreen(
                    replyDraft: draft,
                    officeName: letter.office ?? "Office",
                    onApprove: {
                        performHandOff(letter: letter, draft: draft)
                        router.navigate(to: .replySent(letterID: id))
                    }
                )
            }
        case .replySent(let id):
            if let letter = findLetter(id) {
                ReplySentScreen(
                    officeName: letter.office ?? "Office",
                    channel: letter.replyDraft?.channel ?? .post,
                    sentDate: .now,
                    deadlineTitle: letter.analysis?.deadlines.first?.title,
                    onDone: { router.popToRoot() }
                )
            }
        case .caseDetail(let id):
            if let c = cases.first(where: { $0.id == id }) {
                CaseDetailScreen(
                    settleCase: c,
                    deadlines: deadlines.filter { $0.office != nil && $0.office == c.office },
                    onSetStatus: { setLetterStatus($0, $1) },
                    onLetterTap: { router.navigate(to: .explanation(letterID: $0.id)) },
                    onPrepareAppointmentPack: { router.navigate(to: .appointmentPack(caseID: id)) }
                )
            }
        case .folder(let id):
            if let c = cases.first(where: { $0.id == id }) {
                FolderScreen(folder: c, onDocumentSelected: { router.navigate(to: .documentDetail(documentID: $0.id)) })
            }
        case .documentDetail(let id):
            if let doc = documents.first(where: { $0.id == id }) {
                DocumentDetailScreen(document: doc)
            }
        case .addDocument:
            AddDocumentScreen(existingCases: cases)
        case .appointmentPack(let id):
            if let c = cases.first(where: { $0.id == id }) {
                AppointmentPackScreen(settleCase: c)
            }
        default:
            Text("Not implemented")
        }
    }

    private func setLetterStatus(_ letter: Letter, _ status: LetterStatus) {
        letter.status = status
        if status == .done {
            let titles = letter.analysis?.deadlines.map(\.title) ?? []
            for d in deadlines where titles.contains(d.title) && !d.isClosed {
                d.isClosed = true
                ReminderService.cancelReminders(ids: d.reminderIDs)
                d.reminderIDs = []
            }
        }
        try? context.save()
    }

    private func findLetter(_ id: UUID) -> Letter? {
        cases.flatMap(\.letters).first { $0.id == id }
    }

    // MARK: - Phase 5: Reminders

    private func scheduleDeadlineReminder(_ analysisDeadline: AnalysisDeadline, from letter: Letter) {
        let deadline = Deadline(
            title: analysisDeadline.title,
            dueOn: analysisDeadline.date,
            office: letter.office
        )
        context.insert(deadline)
        try? context.save()

        Task {
            await ReminderService.scheduleDeadlineReminders(
                for: deadline,
                lockScreenDetail: profile?.lockScreenDetail ?? .officeAndDate
            )
            try? context.save()
        }
    }

    private func addDeadlinesToCalendar() {
        let snapshot = deadlines.map { CalendarService.DeadlineSnapshot(title: $0.title, office: $0.office, dueOn: $0.dueOn, isClosed: $0.isClosed) }
        Task {
            await CalendarService.addDeadlines(snapshot)
        }
    }

    // MARK: - Phase 5: Hand-off (SPEC 6.6)

    @MainActor
    private func performHandOff(letter: Letter, draft: ReplyDraft) {
        switch draft.channel {
        case .email(let address):
            showMailComposer = true
            mailRecipient = address
            mailBody = draft.germanText
        case .portal(let url):
            HandOffService.handOffPortal(germanText: draft.germanText, url: url)
        case .post:
            if let data = HandOffService.buildPostPDF(
                letter: letter,
                senderName: profile?.city ?? "",
                senderAddress: ""
            ) {
                postPDFData = data
                showShareSheet = true
            }
        }

        letter.status = .done
        letter.replyDraft?.sentOn = .now

        // Close matching deadline
        if let deadlineTitle = letter.analysis?.deadlines.first?.title,
           let deadline = deadlines.first(where: { $0.title == deadlineTitle && !$0.isClosed }) {
            deadline.isClosed = true
            ReminderService.cancelReminders(ids: deadline.reminderIDs)
            deadline.reminderIDs = []
        }
        try? context.save()
    }
}
