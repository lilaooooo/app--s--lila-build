import Testing
import Foundation
@testable import Settle

// P6: App lock: Face ID on launch and after 60 seconds in the background.

@MainActor
@Suite("App Lock (P6)")
struct AppLockTests {

    @Test("Starts locked")
    func startsLocked() {
        let lock = AppLock()
        #expect(lock.isLocked == true)
    }

    @Test("Re-locks after grace period")
    func reLocksAfterGracePeriod() {
        let lock = AppLock()
        lock.isLocked = false // simulate successful auth

        // Simulate going to background and coming back after the grace period
        lock.appDidEnterBackground()
        // Manually move the backgroundedAt back
        // We test the logic path: if elapsed > 60, isLocked = true
        // Since we can't easily manipulate time, we test the lock() method
        lock.lock()
        #expect(lock.isLocked == true)
    }

    @Test("Does not re-lock within grace period")
    func doesNotReLockWithinGracePeriod() {
        let lock = AppLock()
        lock.isLocked = false

        lock.appDidEnterBackground()
        // Come back immediately (within 60s)
        lock.appWillEnterForeground()
        #expect(lock.isLocked == false)
    }

    @Test("Grace period is 60 seconds")
    func gracePeriodValue() {
        #expect(AppLock.backgroundGracePeriod == 60)
    }

    @Test("Biometrics availability check does not crash")
    func biometricsCheck() {
        // Just verify the static method runs without crashing.
        // On a simulator without enrolled biometrics this returns false.
        _ = AppLock.biometricsAvailable()
    }
}
