import SwiftUI
import SwiftData

@main
struct HealthCompanionApp: App {
    @State private var appState = AppState()
    private let container = AppSchema.makeContainer()

    init() {
        NotificationManager.configure(container: container)
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--seed-sample-data") {
            SampleData.load(into: container.mainContext)
        }
        #endif
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appState)
        }
        .modelContainer(container)
    }
}
