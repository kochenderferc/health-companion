import SwiftUI

// MARK: - Lightweight design system: shared colors, spacing, and card styling.

enum Theme {
    static let accent = Color(red: 0.16, green: 0.40, blue: 0.80)
    static let corner: CGFloat = 16

    /// Gradient used for the Overview hero.
    static let heroGradient = LinearGradient(
        colors: [Color(red: 0.15, green: 0.65, blue: 0.60), Theme.accent],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

/// Standard card surface used across the app.
struct CardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color(.secondarySystemBackground),
                        in: RoundedRectangle(cornerRadius: Theme.corner))
    }
}

extension View {
    func card() -> some View { modifier(CardModifier()) }
}
