import SwiftUI
import SwiftData

@main
struct SettleApp: App {
    let container: ModelContainer
    @State private var appLock = AppLock()

    init() {
        do {
            container = try Persistence.makeContainer()
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView(appLock: appLock)
                .modelContainer(container)
                .task { await ReminderService.pruneToNearest60() }
        }
    }
}
