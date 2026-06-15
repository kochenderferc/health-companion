import Foundation

// MARK: - Transparent, explainable insights engine (ARCHITECTURE.md §6, Tier 1).
// Pure function over the user's data → a list of insights. No diagnosis: every
// insight is an observation plus a "discuss with your doctor" framing, and each
// carries the evidence that triggered it.

struct GeneratedInsight: Identifiable {
    let id = UUID()
    let kind: InsightKind
    let title: String
    let detail: String
    let severity: Severity
    let evidence: [String]
}

/// All the data the engine reasons over. Built from SwiftData queries by the view.
struct InsightInput {
    var summaries: [HealthSampleSummary] = []
    var moods: [MoodEntry] = []
    var journal: [JournalEntry] = []
    var medications: [Medication] = []
    var conditions: [Condition] = []
    var family: [FamilyMember] = []
    var allergies: [Allergy] = []
    var screenings: [Screening] = []
}

enum InsightsEngine {
    static func generate(_ input: InsightInput, now: Date = .now) -> [GeneratedInsight] {
        var out: [GeneratedInsight] = []
        out += healthTrendRules(input, now: now)
        out += mindRules(input, now: now)
        out += journalRules(input, now: now)
        out += medicationRules(input, now: now)
        out += riskRules(input)
        // Most severe first, stable within a severity tier.
        return out.sorted { rank($0.severity) > rank($1.severity) }
    }

    // MARK: Health trends (needs Phase 2 data)

    private static func healthTrendRules(_ input: InsightInput, now: Date) -> [GeneratedInsight] {
        var out: [GeneratedInsight] = []

        if let (recent, baseline) = recentVsBaseline(.restingHeartRate, input.summaries, now: now) {
            let delta = recent - baseline
            if delta >= 5 {
                out.append(GeneratedInsight(
                    kind: .watchItem,
                    title: "Resting heart rate is up",
                    detail: "Your resting heart rate averaged \(int(recent)) bpm this week — about \(int(delta)) bpm above your prior baseline. A short-term rise can follow stress, illness, poor sleep, or alcohol.",
                    severity: delta >= 8 ? .moderate : .mild,
                    evidence: ["This week ~\(int(recent)) bpm vs baseline ~\(int(baseline)) bpm"]
                ))
            }
        }

        if let (recent, baseline) = recentVsBaseline(.sleepDuration, input.summaries, now: now), baseline - recent >= 0.75 {
            out.append(GeneratedInsight(
                kind: .trend,
                title: "Sleep is down this week",
                detail: "You've averaged \(dec(recent)) h of sleep this week, about \(dec(baseline - recent)) h less than usual. Short sleep can affect mood, focus, and recovery.",
                severity: baseline - recent >= 1.5 ? .moderate : .mild,
                evidence: ["This week ~\(dec(recent)) h vs baseline ~\(dec(baseline)) h"]
            ))
        }

        if let (recent, baseline) = recentVsBaseline(.hrv, input.summaries, now: now), recent < baseline * 0.85 {
            out.append(GeneratedInsight(
                kind: .trend,
                title: "Heart rate variability is trending lower",
                detail: "Your HRV is below your recent baseline. Lower HRV often reflects higher stress, fatigue, or insufficient recovery.",
                severity: .mild,
                evidence: ["This week ~\(int(recent)) ms vs baseline ~\(int(baseline)) ms"]
            ))
        }

        if let (recent, baseline) = recentVsBaseline(.steps, input.summaries, now: now), recent < baseline * 0.75 {
            out.append(GeneratedInsight(
                kind: .trend,
                title: "Activity is down",
                detail: "You've taken fewer steps this week than usual. If that's not intentional, a short daily walk can help energy and mood.",
                severity: .mild,
                evidence: ["This week ~\(int(recent)) vs baseline ~\(int(baseline)) steps/day"]
            ))
        }

        return out
    }

    // MARK: Mind (mood + screenings)

    private static func mindRules(_ input: InsightInput, now: Date) -> [GeneratedInsight] {
        var out: [GeneratedInsight] = []
        let weekAgo = days(-7, from: now)

        let recentMoods = input.moods.filter { $0.timestamp >= weekAgo }
        if recentMoods.count >= 3, let avg = mean(recentMoods.map(\.valence)), avg < -0.3 {
            out.append(GeneratedInsight(
                kind: .watchItem,
                title: "Your mood has been low",
                detail: "Your recent check-ins have skewed unpleasant. If this continues, consider reaching out to someone you trust or your doctor.",
                severity: .moderate,
                evidence: ["\(recentMoods.count) check-ins this week, averaging unpleasant"]
            ))
        }

        // Mood ↔ sleep: do lower-mood days line up with shorter sleep?
        if let correlation = moodSleepCorrelation(input, now: now) {
            out.append(correlation)
        }

        // Latest screening band, plus a self-harm safety flag.
        for instrument in ScreeningInstrument.allCases {
            guard let latest = input.screenings.first(where: { $0.instrument == instrument }) else { continue }
            if latest.band != "Minimal" {
                let elevated = latest.band.contains("Moderate") || latest.band.contains("Severe")
                out.append(GeneratedInsight(
                    kind: .watchItem,
                    title: "\(instrument.label.components(separatedBy: " ").first ?? instrument.rawValue) check-in: \(latest.band)",
                    detail: "Your most recent score was \(latest.totalScore) (\(latest.band.lowercased())). This is a screening tool, not a diagnosis — consider sharing it with your doctor.",
                    severity: elevated ? .moderate : .mild,
                    evidence: ["Scored \(latest.totalScore) — \(latest.band)"]
                ))
            }
        }

        if let phq = input.screenings.first(where: { $0.instrument == .phq9 }),
           phq.responses.count > 8, phq.responses[8] > 0 {
            out.append(GeneratedInsight(
                kind: .watchItem,
                title: "Please consider reaching out for support",
                detail: "A recent check-in noted thoughts of being better off dead or hurting yourself. You deserve support right now — the Mind tab has crisis resources, or you can call or text 988 (US).",
                severity: .severe,
                evidence: []
            ))
        }

        return out
    }

    // MARK: Journal (pain patterns)

    private static func journalRules(_ input: InsightInput, now: Date) -> [GeneratedInsight] {
        let monthAgo = days(-30, from: now)
        let painful = input.journal.filter { $0.timestamp >= monthAgo && ($0.painScale ?? 0) >= 4 }
        guard !painful.isEmpty else { return [] }

        var tagCounts: [String: Int] = [:]
        for entry in painful {
            for tag in entry.tags { tagCounts[tag, default: 0] += 1 }
        }

        return tagCounts
            .filter { $0.value >= 3 }
            .sorted { $0.value > $1.value }
            .prefix(2)
            .map { tag, count in
                GeneratedInsight(
                    kind: .watchItem,
                    title: "Recurring “\(tag)” pain",
                    detail: "You've logged “\(tag)” with a pain level of 4+ \(count) times in the past month. A pattern like this is worth raising with your doctor.",
                    severity: count >= 5 ? .moderate : .mild,
                    evidence: ["\(count) painful “\(tag)” entries in 30 days"]
                )
            }
    }

    // MARK: Medication adherence (gentle, only when there's history)

    private static func medicationRules(_ input: InsightInput, now: Date) -> [GeneratedInsight] {
        let weekAgo = days(-7, from: now)
        return input.medications
            .filter { $0.isActive && !$0.events.isEmpty }
            .filter { med in !med.events.contains { $0.taken && $0.timestamp >= weekAgo } }
            .map { med in
                GeneratedInsight(
                    kind: .reminder,
                    title: "No \(med.name) logged this week",
                    detail: "You haven't logged taking \(med.name) in the past week. If you're still taking it, logging doses helps you and your doctor see patterns.",
                    severity: .mild,
                    evidence: []
                )
            }
    }

    // MARK: Risk factors (from records)

    private static func riskRules(_ input: InsightInput) -> [GeneratedInsight] {
        var out: [GeneratedInsight] = []

        let firstDegree = input.family.filter { $0.relation.isFirstDegree && !$0.conditions.isEmpty }
        if !firstDegree.isEmpty {
            let names = Set(firstDegree.flatMap { $0.conditions }).sorted()
            out.append(GeneratedInsight(
                kind: .riskFactor,
                title: "Family history in a close relative",
                detail: "Recorded in a first-degree relative: \(names.joined(separator: ", ")). Conditions that run in close family can raise your own risk — worth mentioning to your doctor.",
                severity: .moderate,
                evidence: firstDegree.map { "\($0.relation.label): \($0.conditions.joined(separator: ", "))" }
            ))
        }

        let severeAllergies = input.allergies.filter { $0.severity == .severe }
        if !severeAllergies.isEmpty {
            out.append(GeneratedInsight(
                kind: .riskFactor,
                title: "Severe allergy on file",
                detail: "You've recorded a severe allergy: \(severeAllergies.map(\.substance).joined(separator: ", ")). Make sure every clinician and pharmacy you use knows.",
                severity: .severe,
                evidence: severeAllergies.map { "\($0.substance): \($0.reaction)" }
            ))
        }

        let chronic = input.conditions.filter { $0.status == .chronic }
        if !chronic.isEmpty {
            out.append(GeneratedInsight(
                kind: .riskFactor,
                title: "Chronic conditions to keep tracking",
                detail: "You're managing \(chronic.count) chronic condition\(chronic.count == 1 ? "" : "s"): \(chronic.map(\.name).joined(separator: ", ")). Keep logging how they're doing.",
                severity: .mild,
                evidence: chronic.map(\.name)
            ))
        }

        return out
    }

    // MARK: - Helpers

    private static func moodSleepCorrelation(_ input: InsightInput, now: Date) -> GeneratedInsight? {
        let sleepByDay = Dictionary(
            input.summaries.filter { $0.metric == .sleepDuration }
                .map { (Calendar.current.startOfDay(for: $0.periodStart), $0.value) },
            uniquingKeysWith: { a, _ in a }
        )
        var pleasantSleep: [Double] = []
        var unpleasantSleep: [Double] = []
        for mood in input.moods {
            let day = Calendar.current.startOfDay(for: mood.timestamp)
            guard let sleep = sleepByDay[day] else { continue }
            if mood.valence >= 0 { pleasantSleep.append(sleep) } else { unpleasantSleep.append(sleep) }
        }
        guard pleasantSleep.count >= 2, unpleasantSleep.count >= 2,
              let p = mean(pleasantSleep), let u = mean(unpleasantSleep),
              p - u >= 0.75 else { return nil }
        return GeneratedInsight(
            kind: .trend,
            title: "Lower-mood days line up with less sleep",
            detail: "On days you felt less pleasant, you'd slept about \(dec(p - u)) h less than on better days. Sleep and mood often reinforce each other.",
            severity: .mild,
            evidence: ["Pleasant days ~\(dec(p)) h vs lower-mood days ~\(dec(u)) h"]
        )
    }

    /// (recentAvg, baselineAvg) for a metric: last 7 days vs the prior window.
    private static func recentVsBaseline(_ metric: HealthMetric, _ summaries: [HealthSampleSummary], now: Date) -> (Double, Double)? {
        let series = summaries.filter { $0.metric == metric }
        guard series.count >= 8 else { return nil }
        let weekAgo = days(-7, from: now)
        let recent = series.filter { $0.periodStart >= weekAgo }.map(\.value)
        let baseline = series.filter { $0.periodStart < weekAgo }.map(\.value)
        guard let r = mean(recent), let b = mean(baseline) else { return nil }
        return (r, b)
    }

    private static func mean(_ xs: [Double]) -> Double? {
        xs.isEmpty ? nil : xs.reduce(0, +) / Double(xs.count)
    }

    private static func days(_ n: Int, from date: Date) -> Date {
        Calendar.current.date(byAdding: .day, value: n, to: date) ?? date
    }

    private static func rank(_ s: Severity) -> Int {
        switch s { case .severe: 3; case .moderate: 2; case .mild: 1 }
    }

    private static func int(_ value: Double) -> Int { Int(value.rounded()) }
    private static func dec(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(1)))
    }
}
