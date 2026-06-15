import Foundation

// MARK: - Shared mapping from mood valence (-1…+1) to an emoji face.
// Used by the Mind tab and the Overview so they stay consistent.

enum MoodFace {
    static func emoji(for valence: Double) -> String {
        switch valence {
        case ..<(-0.6): "😣"
        case ..<(-0.2): "🙁"
        case ..<0.2: "😐"
        case ..<0.6: "🙂"
        default: "😄"
        }
    }

    static func label(for valence: Double) -> String {
        switch valence {
        case ..<(-0.6): "Very Unpleasant"
        case ..<(-0.2): "Unpleasant"
        case ..<0.2: "Neutral"
        case ..<0.6: "Pleasant"
        default: "Very Pleasant"
        }
    }
}
