import SwiftUI

// MARK: - Honest placeholder used by screens whose features land in a later phase.
// Keeps the scaffold runnable and self-documenting.

struct PhaseBanner: View {
    let title: String
    let phase: String
    let detail: String
    var systemImage: String = "hammer.fill"

    var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: systemImage)
        } description: {
            VStack(spacing: 6) {
                Text(detail)
                Text(phase)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tint)
            }
        }
    }
}
