import SwiftUI

/// Full-screen onboarding A1 → A7. Phase 2 connects Face ID and notification permission.
struct OnboardingFlow: View {
    @State private var step = 0
    @State private var language = "en"
    @State private var city = ""
    @State private var arrivalMonth = Date.now
    @State private var situations: [Situation] = []
    @State private var pushEnabled = true
    @State private var emailEnabled = false
    @State private var calendarEnabled = false
    var onComplete: (UserProfile) -> Void

    var body: some View {
        Group {
            switch step {
            case 0:
                WelcomeScreen(
                    onGetStarted: { step = 1 },
                    onAlreadyHaveAccount: { completeWithSample() }
                )
            case 1:
                IntroScreen(onDone: { step = 2 })
            case 2:
                PrivacyScreen(
                    onProtectWithFaceID: { step = 3 },
                    onNotNow: { step = 3 }
                )
            case 3:
                LanguageScreen(selectedLanguage: $language, onContinue: { step = 4 })
            case 4:
                SituationScreen(city: $city, arrivalMonth: $arrivalMonth, situations: $situations, onContinue: { step = 5 })
            case 5:
                RemindersScreen(pushEnabled: $pushEnabled, emailEnabled: $emailEnabled, calendarEnabled: $calendarEnabled, onContinue: { step = 6 })
            default:
                SuccessScreen(profile: buildProfile(), onScanFirstLetter: { onComplete(buildProfile()) })
            }
        }
        .animation(.easeInOut(duration: 0.25), value: step)
    }

    private func buildProfile() -> UserProfile {
        UserProfile(
            explanationLanguage: language,
            city: city,
            arrivalMonth: arrivalMonth,
            situations: situations,
            remindersPush: pushEnabled,
            remindersEmail: emailEnabled,
            remindersCalendar: calendarEnabled
        )
    }

    private func completeWithSample() {
        #if DEBUG
        onComplete(SampleData.profile)
        #endif
    }
}
