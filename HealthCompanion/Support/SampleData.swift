#if DEBUG
import Foundation
import SwiftData

// MARK: - Developer-only sample data. Compiled out of Release builds entirely.
// Triggered from Settings ▸ Developer, or via the "--seed-sample-data" launch argument.

enum SampleData {
    private static let calendar = Calendar.current
    private static func daysAgo(_ n: Int) -> Date {
        calendar.date(byAdding: .day, value: -n, to: .now) ?? .now
    }

    @MainActor
    static func load(into context: ModelContext) {
        // Conditions
        context.insert(Condition(name: "Migraine", status: .chronic,
                                 onsetDate: daysAgo(900), severity: .moderate,
                                 notes: "Usually triggered by poor sleep."))
        context.insert(Condition(name: "Asthma", status: .chronic, onsetDate: daysAgo(3000)))
        context.insert(Condition(name: "Ankle sprain", status: .resolved,
                                 onsetDate: daysAgo(120), severity: .mild))

        // Medications (+ a couple of adherence events)
        let sumatriptan = Medication(name: "Sumatriptan", dose: "50", unit: "mg",
                                     route: "oral", frequency: .asNeeded, reason: "Migraine relief")
        context.insert(sumatriptan)
        context.insert(MedicationEvent(timestamp: daysAgo(0), taken: true, medication: sumatriptan))
        context.insert(MedicationEvent(timestamp: daysAgo(2), taken: true, medication: sumatriptan))

        let inhaler = Medication(name: "Albuterol inhaler", dose: "90", unit: "mcg",
                                 route: "inhaled", frequency: .twiceDaily, reason: "Asthma")
        context.insert(inhaler)

        // Allergy (severe → shows in "Things to discuss")
        context.insert(Allergy(substance: "Penicillin", reaction: "Hives and swelling", severity: .severe))
        context.insert(Allergy(substance: "Pollen", reaction: "Sneezing", severity: .mild))

        // Immunization
        context.insert(Immunization(name: "Influenza", date: daysAgo(210), doseNumber: 1))

        // Family history (first-degree → risk flag)
        context.insert(FamilyMember(relation: .father, isAlive: true,
                                    conditions: ["Heart disease", "Type 2 diabetes"]))
        context.insert(FamilyMember(relation: .mother, isAlive: true,
                                    conditions: ["High blood pressure"]))

        // Journal entries with pain
        context.insert(JournalEntry(timestamp: daysAgo(0), title: "Rough morning",
                                    body: "Migraine started after a bad night's sleep.",
                                    painScale: 7, tags: ["migraine", "sleep"]))
        context.insert(JournalEntry(timestamp: daysAgo(1), title: "Lower back",
                                    body: "Sore after lifting boxes.",
                                    painScale: 4, tags: ["back"]))
        context.insert(JournalEntry(timestamp: daysAgo(3), title: "Feeling better",
                                    body: "Mild headache but manageable.",
                                    painScale: 2, tags: ["migraine"]))
        context.insert(JournalEntry(timestamp: daysAgo(5), title: "Good day",
                                    body: "No symptoms, went for a walk.",
                                    tags: ["exercise"]))

        // Moods
        context.insert(MoodEntry(timestamp: daysAgo(0), valence: 0.4,
                                 labels: ["Calm", "Grateful"], associations: ["Self-care"]))
        context.insert(MoodEntry(timestamp: daysAgo(1), valence: -0.5,
                                 labels: ["Stressed", "Tired"], associations: ["Work", "Sleep"]))
        context.insert(MoodEntry(timestamp: daysAgo(2), valence: 0.1,
                                 labels: ["Neutral"], associations: ["Health"]))

        // Screenings (scored via the real catalog)
        let phq = [1, 1, 2, 1, 0, 1, 1, 0, 0]
        let phqTotal = phq.reduce(0, +)
        context.insert(Screening(instrument: .phq9, takenAt: daysAgo(1),
                                 responses: phq, totalScore: phqTotal,
                                 band: ScreeningDefinition.phq9.band(phqTotal)))
        let gad = [1, 1, 1, 0, 0, 1, 1]
        let gadTotal = gad.reduce(0, +)
        context.insert(Screening(instrument: .gad7, takenAt: daysAgo(1),
                                 responses: gad, totalScore: gadTotal,
                                 band: ScreeningDefinition.gad7.band(gadTotal)))

        // Fake Apple Watch / Health metrics so the charts render in the Simulator
        // (which has no real HealthKit data). The recent week is deliberately worse
        // than the baseline (a "stressful week") so the insights engine has signal.
        for i in 0..<14 {
            let day = calendar.startOfDay(for: daysAgo(i))
            let recent = i < 7
            let restingHR = recent ? 68 + Double(i % 3) : 59 + Double(i % 3)   // up ~9 bpm
            let hrv = recent ? 42 + Double(i % 4) : 58 + Double(i % 4)         // down
            let sleep = recent ? 5.8 + Double(i % 2) * 0.3 : 7.6 + Double(i % 2) * 0.2  // down ~1.6h
            let steps = recent ? 4200 + Double((i * 300) % 1500) : 8400 + Double((i * 300) % 2000)
            context.insert(HealthSampleSummary(metric: .restingHeartRate, periodStart: day, value: restingHR, unit: "bpm", source: "Sample"))
            context.insert(HealthSampleSummary(metric: .hrv, periodStart: day, value: hrv, unit: "ms", source: "Sample"))
            context.insert(HealthSampleSummary(metric: .sleepDuration, periodStart: day, value: sleep, unit: "h", source: "Sample"))
            context.insert(HealthSampleSummary(metric: .steps, periodStart: day, value: steps, unit: "steps", source: "Sample"))
        }

        try? context.save()
    }

    @MainActor
    static func deleteAll(from context: ModelContext) {
        try? context.delete(model: Condition.self)
        try? context.delete(model: Procedure.self)
        try? context.delete(model: Allergy.self)
        try? context.delete(model: Immunization.self)
        try? context.delete(model: FamilyMember.self)
        try? context.delete(model: MedicationEvent.self)
        try? context.delete(model: Medication.self)
        try? context.delete(model: JournalEntry.self)
        try? context.delete(model: MoodEntry.self)
        try? context.delete(model: Screening.self)
        try? context.delete(model: HealthSampleSummary.self)
        try? context.delete(model: Insight.self)
        try? context.save()
    }
}
#endif
