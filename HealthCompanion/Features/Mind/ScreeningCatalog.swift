import Foundation

// MARK: - PHQ-9 / GAD-7 question banks and scoring (ARCHITECTURE.md §5.7).
// These are widely used, public-domain screening questionnaires. Scores here are
// shown as informational bands only — never as a diagnosis. The PHQ-9 self-harm
// item triggers crisis resources in the UI.

struct ScreeningDefinition {
    let instrument: ScreeningInstrument
    let prompt: String
    let questions: [String]
    let options: [String]          // index == score value
    /// Returns an informational band label for a total score.
    let band: (Int) -> String
    /// Index of an item that, if answered above zero, should surface crisis support.
    let safetyItemIndex: Int?

    var maxScore: Int { questions.count * (options.count - 1) }

    static let sharedFrequencyOptions = [
        "Not at all",
        "Several days",
        "More than half the days",
        "Nearly every day",
    ]

    static let phq9 = ScreeningDefinition(
        instrument: .phq9,
        prompt: "Over the last 2 weeks, how often have you been bothered by the following?",
        questions: [
            "Little interest or pleasure in doing things",
            "Feeling down, depressed, or hopeless",
            "Trouble falling or staying asleep, or sleeping too much",
            "Feeling tired or having little energy",
            "Poor appetite or overeating",
            "Feeling bad about yourself — or that you are a failure or have let yourself or your family down",
            "Trouble concentrating on things, such as reading or watching television",
            "Moving or speaking so slowly that others could have noticed — or being so fidgety or restless that you move around much more than usual",
            "Thoughts that you would be better off dead, or of hurting yourself in some way",
        ],
        options: sharedFrequencyOptions,
        band: { score in
            switch score {
            case 0...4: "Minimal"
            case 5...9: "Mild"
            case 10...14: "Moderate"
            case 15...19: "Moderately severe"
            default: "Severe"
            }
        },
        safetyItemIndex: 8
    )

    static let gad7 = ScreeningDefinition(
        instrument: .gad7,
        prompt: "Over the last 2 weeks, how often have you been bothered by the following?",
        questions: [
            "Feeling nervous, anxious, or on edge",
            "Not being able to stop or control worrying",
            "Worrying too much about different things",
            "Trouble relaxing",
            "Being so restless that it is hard to sit still",
            "Becoming easily annoyed or irritable",
            "Feeling afraid, as if something awful might happen",
        ],
        options: sharedFrequencyOptions,
        band: { score in
            switch score {
            case 0...4: "Minimal"
            case 5...9: "Mild"
            case 10...14: "Moderate"
            default: "Severe"
            }
        },
        safetyItemIndex: nil
    )

    static func definition(for instrument: ScreeningInstrument) -> ScreeningDefinition {
        switch instrument {
        case .phq9: phq9
        case .gad7: gad7
        }
    }
}
