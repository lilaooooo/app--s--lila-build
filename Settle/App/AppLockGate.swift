import SwiftUI

/// P6: shows a blurred cover when the app is locked. Authenticates on appear.
/// Also covers the app switcher snapshot.
struct AppLockGate<Content: View>: View {
    let appLock: AppLock
    let isEnabled: Bool
    @ViewBuilder var content: Content

    @State private var isAuthenticating = false
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            content

            if isEnabled && appLock.isLocked {
                lockOverlay
            }
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            guard isEnabled else { return }
            if newPhase == .background {
                appLock.appDidEnterBackground()
            } else if newPhase == .active, oldPhase == .background || oldPhase == .inactive {
                appLock.appWillEnterForeground()
                if appLock.isLocked {
                    authenticate()
                }
            }
        }
        .task {
            guard isEnabled, appLock.isLocked else { return }
            authenticate()
        }
    }

    private var lockOverlay: some View {
        ZStack {
            // Blurred cover for app switcher snapshot, SPEC.md P6
            Color.ground.ignoresSafeArea()

            VStack(spacing: 24) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(.olive)
                Text("Settle is locked")
                    .font(Serif.regular(28))
                    .foregroundStyle(.ink)
                PrimaryButton(title: "Unlock", icon: "faceid") {
                    authenticate()
                }
                .padding(.horizontal, 60)
            }
        }
        .transition(.opacity)
    }

    private func authenticate() {
        guard !isAuthenticating else { return }
        isAuthenticating = true
        Task { @MainActor in
            _ = await appLock.authenticate()
            isAuthenticating = false
        }
    }
}
