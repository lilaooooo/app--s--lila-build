import SwiftUI

// Central navigation for the MVP. Phase 1: all screens reachable from the tab bar.
// Phase 2 adds the onboarding gate (profiles) and the app lock gate.

enum AppRoute: Hashable {
    // Onboarding
    case welcome, intro, privacy, language, situation, reminders, success

    // Letters
    case scan
    case reading
    case explanation(letterID: UUID)
    case lowConfidence(letterID: UUID)
    case approveReply(letterID: UUID)
    case replySent(letterID: UUID)

    // Vault
    case caseDetail(caseID: UUID)
    case folder(caseID: UUID)
    case documentDetail(documentID: UUID)
    case addDocument
    case appointmentPack(caseID: UUID)
}

@Observable
final class AppRouter {
    var selectedTab: AppTab = .home
    var homePath = NavigationPath()
    var documentsPath = NavigationPath()
    var deadlinesPath = NavigationPath()
    var profilePath = NavigationPath()

    /// Whether the user has completed onboarding. Phase 2 reads this from SwiftData.
    var hasCompletedOnboarding: Bool = false

    /// Whether to show the onboarding flow.
    var showOnboarding: Bool {
        !hasCompletedOnboarding
    }

    func navigate(to route: AppRoute) {
        switch route {
        case .welcome, .intro, .privacy, .language, .situation, .reminders, .success:
            break // Onboarding is a full-screen cover, not tab navigation
        case .scan, .reading, .explanation, .lowConfidence, .approveReply, .replySent, .caseDetail, .appointmentPack:
            selectedTab = .home
            homePath.append(route)
        case .folder, .documentDetail, .addDocument:
            selectedTab = .documents
            documentsPath.append(route)
        }
    }

    func popToRoot() {
        switch selectedTab {
        case .home: homePath = NavigationPath()
        case .documents: documentsPath = NavigationPath()
        case .deadlines: deadlinesPath = NavigationPath()
        case .profile: profilePath = NavigationPath()
        }
    }
}
