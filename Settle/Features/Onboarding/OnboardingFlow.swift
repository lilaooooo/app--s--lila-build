import SwiftUI
import LocalAuthentication
import UserNotifications

/// Full-screen onboarding A1 → A7.
/// Phase 2: Face ID request on A3, notification permission on A6, saves to SwiftData.
struct OnboardingFlow: View {
    @State private var step = 0
    @State private var language = "en"
    @State private var name = ""
    @State private var city = ""
    @State private var arrivalMonth = Date.now
    @State private var situations: [Situation] = []
    @State private var pushEnabled = true
    @State private var emailEnabled = false
    @State private var calendarEnabled = false
    @State private var appLockEnabled = false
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
                    onProtectWithFaceID: { requestFaceID() },
                    onNotNow: { appLockEnabled = false; step = 3 }
                )
            case 3:
                LanguageScreen(selectedLanguage: $language, onContinue: { step = 4 })
            case 4:
                SituationScreen(name: $name, city: $city, arrivalMonth: $arrivalMonth, situations: $situations, onContinue: { step = 5 })
            case 5:
                RemindersScreen(pushEnabled: $pushEnabled, emailEnabled: $emailEnabled, calendarEnabled: $calendarEnabled, onContinue: { requestNotifications() })
            default:
                SuccessScreen(profile: buildProfile(), onScanFirstLetter: { onComplete(buildProfile()) })
            }
        }
        .animation(.easeInOut(duration: 0.25), value: step)
    }

    private func buildProfile() -> UserProfile {
        UserProfile(
            name: name.trimmingCharacters(in: .whitespaces),
            explanationLanguage: language,
            city: city,
            arrivalMonth: arrivalMonth,
            situations: situations,
            remindersPush: pushEnabled,
            remindersEmail: emailEnabled,
            remindersCalendar: calendarEnabled,
            appLockEnabled: appLockEnabled
        )
    }

    // MARK: - A3: Face ID

    private func requestFaceID() {
        let context = LAContext()
        var error: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            Task {
                do {
                    let success = try await context.evaluatePolicy(
                        .deviceOwnerAuthenticationWithBiometrics,
                        localizedReason: "Enable Face ID to protect your letters and documents"
                    )
                    appLockEnabled = success
                } catch {
                    // Denied or cancelled — continue with lock off (AC: A3)
                    appLockEnabled = false
                }
                step = 3
            }
        } else {
            // No biometrics available — skip silently (AC: A3)
            appLockEnabled = false
            step = 3
        }
    }

    // MARK: - A6: Notification permission (AC: request only after user taps)

    private func requestNotifications() {
        guard pushEnabled else { step = 6; return }
        Task {
            let center = UNUserNotificationCenter.current()
            do {
                let granted = try await center.requestAuthorization(options: [.alert, .badge, .sound])
                if !granted { pushEnabled = false }
            } catch {
                pushEnabled = false
            }
            step = 6
        }
    }

    private func completeWithSample() {
        #if DEBUG
        onComplete(SampleData.makeProfile())
        #endif
    }
}
