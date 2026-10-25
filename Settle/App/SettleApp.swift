import SwiftUI
import SwiftData

@main
struct SettleApp: App {
    let container: ModelContainer
    @State private var appLock = AppLock()

    init() {
        Self.styleNavigationTitles()
        do {
            container = try Persistence.makeContainer()
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    #if DEBUG
    @State private var showShowcase = false
    #endif

    /// Navigation titles ("Home", "Deadlines", ...) use the serif accent face like headlines.
    private static func styleNavigationTitles() {
        func serif(_ size: CGFloat) -> UIFont {
            if let f = UIFont(name: "InstrumentSerif-Regular", size: size) { return f }
            let base = UIFont.systemFont(ofSize: size, weight: .regular)
            return base.fontDescriptor.withDesign(.serif).map { UIFont(descriptor: $0, size: size) } ?? base
        }
        let ink = UIColor(red: 0x21 / 255, green: 0x1F / 255, blue: 0x1C / 255, alpha: 1)
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.largeTitleTextAttributes = [.font: serif(38), .foregroundColor: ink]
        appearance.titleTextAttributes = [.font: serif(20), .foregroundColor: ink]
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some Scene {
        WindowGroup {
            ContentView(appLock: appLock)
                .modelContainer(container)
                .task { await ReminderService.pruneToNearest60() }
                #if DEBUG
                .overlay(alignment: .bottomTrailing) {
                    if !ProcessInfo.processInfo.arguments.contains("-hideShowcase") {
                    Button { showShowcase = true } label: {
                        Image(systemName: "play.rectangle")
                            .font(.system(size: 14))
                            .padding(8)
                            .background(.ultraThinMaterial, in: .circle)
                    }
                    .padding(.trailing, 6)
                    .padding(.bottom, 2)
                    }
                }
                .fullScreenCover(isPresented: $showShowcase) {
                    ShowcaseScreen { showShowcase = false }
                }
                #endif
        }
    }
}
