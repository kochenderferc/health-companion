import SwiftUI

// MARK: - Root tab navigation (ARCHITECTURE.md §8).

struct MainTabView: View {
    @State private var selection = 0

    init() {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--start-tab-health") {
            _selection = State(initialValue: 3)
        }
        #endif
    }

    var body: some View {
        TabView(selection: $selection) {
            OverviewView()
                .tabItem { Label("Overview", systemImage: "square.grid.2x2.fill") }.tag(0)
            JournalView()
                .tabItem { Label("Journal", systemImage: "book.fill") }.tag(1)
            MindView()
                .tabItem { Label("Mind", systemImage: "brain.head.profile") }.tag(2)
            HealthDataView()
                .tabItem { Label("Health", systemImage: "heart.fill") }.tag(3)
            RecordsView()
                .tabItem { Label("Records", systemImage: "folder.fill") }.tag(4)
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }.tag(5)
        }
    }
}

#Preview {
    MainTabView()
        .environment(AppState())
        .modelContainer(AppSchema.makeContainer(inMemory: true))
}
