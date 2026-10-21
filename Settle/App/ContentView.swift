import SwiftUI

/// Root view. Shows onboarding or the main tab bar.
struct ContentView: View {
    @State private var router = AppRouter()
    @State private var profile = SampleData.profile

    var body: some View {
        if router.showOnboarding {
            OnboardingFlow { newProfile in
                profile = newProfile
                router.hasCompletedOnboarding = true
            }
        } else {
            mainTabs
        }
    }

    // MARK: - Main tabs

    private var mainTabs: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $router.selectedTab) {
                // Home
                NavigationStack(path: $router.homePath) {
                    HomeScreen(
                        cases: SampleData.allCases,
                        deadlines: SampleData.allDeadlines,
                        onScan: { router.navigate(to: .scan) },
                        onCaseSelected: { router.navigate(to: .caseDetail(caseID: $0.id)) },
                        onLetterSelected: { _ in }
                    )
                    .navigationDestination(for: AppRoute.self) { route in
                        routeView(route)
                    }
                }
                .tag(AppTab.home)

                // Documents
                NavigationStack(path: $router.documentsPath) {
                    DocumentsScreen(
                        cases: SampleData.allCases,
                        documents: SampleData.allDocuments,
                        onCaseSelected: { router.navigate(to: .caseDetail(caseID: $0.id)) },
                        onDocumentSelected: { router.navigate(to: .documentDetail(documentID: $0.id)) },
                        onAdd: { router.navigate(to: .addDocument) }
                    )
                    .navigationDestination(for: AppRoute.self) { route in
                        routeView(route)
                    }
                }
                .tag(AppTab.documents)

                // Deadlines
                NavigationStack(path: $router.deadlinesPath) {
                    DeadlinesScreen(deadlines: SampleData.allDeadlines)
                }
                .tag(AppTab.deadlines)

                // Profile
                NavigationStack(path: $router.profilePath) {
                    ProfileScreen(profile: profile)
                }
                .tag(AppTab.profile)
            }
            .tabViewStyle(.tabBarOnly)
            .toolbar(.hidden, for: .tabBar)

            TabBar(
                selection: $router.selectedTab,
                deadlineBadge: SampleData.allDeadlines.filter { !$0.isClosed && $0.dueOn != nil }.count
            )
        }
    }

    // MARK: - Route resolver

    @ViewBuilder
    private func routeView(_ route: AppRoute) -> some View {
        switch route {
        case .scan:
            ScanScreen { router.popToRoot() }
        case .reading(let id):
            ReadingScreen(letterID: id, onCancel: { router.popToRoot() }) { letterID in
                router.navigate(to: .explanation(letterID: letterID))
            }
        case .explanation(let id):
            if let letter = findLetter(id) {
                ExplanationScreen(
                    letter: letter,
                    onPrepareReply: { router.navigate(to: .approveReply(letterID: id)) }
                )
            }
        case .lowConfidence(let id):
            if let letter = findLetter(id) {
                LowConfidenceScreen(letter: letter)
            }
        case .approveReply(let id):
            if let letter = findLetter(id), let draft = letter.replyDraft {
                ApproveReplyScreen(
                    replyDraft: draft,
                    officeName: letter.office ?? "Office",
                    onApprove: { router.navigate(to: .replySent(letterID: id)) }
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
            if let c = SampleData.allCases.first(where: { $0.id == id }) {
                CaseDetailScreen(
                    settleCase: c,
                    onPrepareAppointmentPack: { router.navigate(to: .appointmentPack(caseID: id)) }
                )
            }
        case .documentDetail(let id):
            if let doc = SampleData.allDocuments.first(where: { $0.id == id }) {
                DocumentDetailScreen(document: doc)
            }
        case .addDocument:
            AddDocumentScreen(existingCases: SampleData.allCases)
        case .appointmentPack(let id):
            if let c = SampleData.allCases.first(where: { $0.id == id }) {
                AppointmentPackScreen(settleCase: c)
            }
        default:
            Text("Not implemented")
        }
    }

    private func findLetter(_ id: UUID) -> Letter? {
        SampleData.allCases.flatMap(\.letters).first { $0.id == id }
    }
}
