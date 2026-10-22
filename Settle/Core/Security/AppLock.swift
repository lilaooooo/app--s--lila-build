import LocalAuthentication
import SwiftUI
import os

// SPEC.md P6: Face ID on launch and after 60 seconds in background.
// App switcher shows a blurred cover.

private let logger = Logger(subsystem: "app.settle", category: "applock")

@MainActor
@Observable
final class AppLock {

    var isLocked: Bool = true

    /// How long the app can be in the background before re-locking.
    static let backgroundGracePeriod: TimeInterval = 60

    private var backgroundedAt: Date?

    // MARK: - Authenticate

    /// Attempt Face ID / passcode unlock.
    func authenticate() async -> Bool {
        let context = LAContext()
        var error: NSError?

        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            logger.warning("Biometrics unavailable: \(error?.localizedDescription ?? "unknown", privacy: .public)")
            // Passcode fallback is included in .deviceOwnerAuthentication
            return false
        }

        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: "Unlock Settle to view your letters and documents"
            )
            if success {
                isLocked = false
            }
            return success
        } catch {
            logger.error("Auth failed: \(error.localizedDescription, privacy: .public)")
            return false
        }
    }

    /// Check if biometrics are available (for onboarding A3).
    static func biometricsAvailable() -> Bool {
        let context = LAContext()
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }

    // MARK: - Background tracking

    func appDidEnterBackground() {
        backgroundedAt = Date()
    }

    func appWillEnterForeground() {
        guard let backgroundedAt else { return }
        let elapsed = Date().timeIntervalSince(backgroundedAt)
        if elapsed > Self.backgroundGracePeriod {
            isLocked = true
            logger.info("Re-locked after \(Int(elapsed))s in background")
        }
        self.backgroundedAt = nil
    }

    /// Lock immediately (for testing, or when delete-everything runs).
    func lock() {
        isLocked = true
    }
}
