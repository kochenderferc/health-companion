import SwiftUI

struct SettingsView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var context

    var body: some View {
        @Bindable var appState = appState
        NavigationStack {
            List {
                #if DEBUG
                Section("Developer") {
                    Button {
                        SampleData.load(into: context)
                    } label: {
                        Label("Load sample data", systemImage: "wand.and.stars")
                    }
                    Button(role: .destructive) {
                        SampleData.deleteAll(from: context)
                    } label: {
                        Label("Delete all data", systemImage: "trash")
                    }
                }
                #endif

                Section("Privacy & Security") {
                    Toggle("Require Face ID / Passcode", isOn: $appState.lockEnabled)
                    LabeledContent("Data storage", value: "This device only")
                    LabeledContent("Network access", value: "None")
                }

                Section {
                    NavigationLink {
                        ExportView()
                    } label: {
                        Label("Doctor summary (PDF)", systemImage: "doc.text")
                    }
                    NavigationLink {
                        CrisisResourcesView()
                    } label: {
                        Label("Get help now", systemImage: "lifepreserver.fill")
                    }
                }

                Section {
                    NavigationLink {
                        aboutView
                    } label: {
                        Label("About this app", systemImage: "info.circle")
                    }
                } footer: {
                    Text("Informational only. Not a medical device and not a substitute for professional care.")
                }
            }
            .navigationTitle("Settings")
        }
    }

    private var aboutView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Health Companion")
                    .font(.title2.bold())
                Text("A private, on-device place to organize your health history, medications, family history, mental health, and Apple Health data — and to spot patterns worth discussing with your doctor.")
                Text("This app does not diagnose conditions, does not provide treatment advice, and is not a substitute for professional medical care. In an emergency, call your local emergency number.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    SettingsView()
        .environment(AppState())
}
