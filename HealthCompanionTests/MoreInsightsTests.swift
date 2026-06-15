import XCTest
@testable import HealthCompanion

final class MoreInsightsTests: XCTestCase {
    let now = Date(timeIntervalSince1970: 1_700_000_000)
    private func day(_ k: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -k, to: now)!
    }

    func testSleepDropIsFlagged() {
        var summaries: [HealthSampleSummary] = []
        for k in 0..<14 {
            let hours = k < 7 ? 5.5 : 8.0
            summaries.append(HealthSampleSummary(metric: .sleepDuration, periodStart: day(k), value: hours, unit: "h"))
        }
        let out = InsightsEngine.generate(InsightInput(summaries: summaries), now: now)
        XCTAssertTrue(out.contains { $0.title.contains("Sleep is down") })
    }

    func testRecurringPainTagIsFlagged() {
        let entries = (0..<3).map {
            JournalEntry(timestamp: day($0), painScale: 6, tags: ["migraine"])
        }
        let out = InsightsEngine.generate(InsightInput(journal: entries), now: now)
        XCTAssertTrue(out.contains { $0.title.localizedCaseInsensitiveContains("migraine") })
    }

    func testMedicationAdherenceReminder() {
        let med = Medication(name: "Metformin")
        med.events = [MedicationEvent(timestamp: day(20), taken: true, medication: med)] // last taken long ago
        let out = InsightsEngine.generate(InsightInput(medications: [med]), now: now)
        XCTAssertTrue(out.contains { $0.kind == .reminder && $0.title.contains("Metformin") })
    }

    func testMoodSleepCorrelation() {
        let moods = [
            MoodEntry(timestamp: day(0), valence: 0.6),
            MoodEntry(timestamp: day(1), valence: 0.5),
            MoodEntry(timestamp: day(2), valence: -0.5),
            MoodEntry(timestamp: day(3), valence: -0.6),
        ]
        let summaries = [
            HealthSampleSummary(metric: .sleepDuration, periodStart: day(0), value: 8.0, unit: "h"),
            HealthSampleSummary(metric: .sleepDuration, periodStart: day(1), value: 8.2, unit: "h"),
            HealthSampleSummary(metric: .sleepDuration, periodStart: day(2), value: 6.0, unit: "h"),
            HealthSampleSummary(metric: .sleepDuration, periodStart: day(3), value: 5.8, unit: "h"),
        ]
        let out = InsightsEngine.generate(InsightInput(summaries: summaries, moods: moods), now: now)
        XCTAssertTrue(out.contains { $0.title.contains("less sleep") })
    }
}
