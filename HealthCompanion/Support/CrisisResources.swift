import SwiftUI

// MARK: - Always-available crisis routing (ARCHITECTURE.md §6 safety rails).
// The app never counsels or diagnoses — it routes to professional help.

struct CrisisResource: Identifiable {
    let id = UUID()
    let name: String
    let detail: String
    /// tel: or sms: URL for one-tap contact, when available.
    let action: URL?
    let actionLabel: String
}

enum CrisisResources {
    // US defaults for the prototype. Localize / regionalize before any wider release.
    static let all: [CrisisResource] = [
        CrisisResource(
            name: "988 Suicide & Crisis Lifeline",
            detail: "Free, confidential support 24/7 (US). Call or text 988.",
            action: URL(string: "tel://988"),
            actionLabel: "Call 988"
        ),
        CrisisResource(
            name: "Crisis Text Line",
            detail: "Text HOME to 741741 to reach a trained counselor (US).",
            action: URL(string: "sms://741741&body=HOME"),
            actionLabel: "Text 741741"
        ),
        CrisisResource(
            name: "Emergency Services",
            detail: "If you or someone else is in immediate danger, call 911.",
            action: URL(string: "tel://911"),
            actionLabel: "Call 911"
        ),
    ]
}

struct CrisisResourcesView: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        List {
            Section {
                Text("If you are in crisis or thinking about harming yourself, you are not alone. Reach out — these lines are free and confidential.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            ForEach(CrisisResources.all) { resource in
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(resource.name).font(.headline)
                        Text(resource.detail)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        if let action = resource.action {
                            Button {
                                openURL(action)
                            } label: {
                                Label(resource.actionLabel, systemImage: "phone.fill")
                            }
                            .buttonStyle(.borderedProminent)
                            .padding(.top, 4)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("Get Help Now")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack { CrisisResourcesView() }
}
