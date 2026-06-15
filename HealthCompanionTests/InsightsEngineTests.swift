import XCTest
@testable import HealthCompanion

final class InsightsEngineTests: XCTestCase {
    let now = Date(timeIntervalSince1970: 1_700_000_000)
    private func day(_ k: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -k, to: now)!
    }

    func testRestingHeartRateRiseIsFlagged() {
        var summaries: [HealthSampleSummary] = []
        for k in 0..<14 {
            let value = k < 7 ? 72.0 : 60.0   // recent week elevated
            summaries.append(HealthSampleSummary(metric: .restingHeartRate, periodStart: day(k), value: value, unit: "bpm"))
        }
        let out = InsightsEngine.generate(InsightInput(summaries: summaries), now: now)
        XCTAssertTrue(out.contains { $0.title.contains("Resting heart rate") })
    }

    func testStableHeartRateIsNotFlagged() {
        var summaries: [HealthSampleSummary] = []
        for k in 0..<14 {
            summaries.append(HealthSampleSummary(metric: .restingHeartRate, periodStart: day(k), value: 61, unit: "bpm"))
        }
        let out = InsightsEngine.generate(InsightInput(summaries: summaries), now: now)
        XCTAssertFalse(out.contains { $0.title.contains("Resting heart rate") })
    }

    func testSevereAllergyIsRiskFactor() {
        let allergy = Allergy(substance: "Penicillin", reaction: "Hives", severity: .severe)
        let out = InsightsEngine.generate(InsightInput(allergies: [allergy]), now: now)
        XCTAssertTrue(out.contains { $0.kind == .riskFactor && $0.severity == .severe })
    }

    func testFirstDegreeFamilyHistoryIsRiskFactor() {
        let father = FamilyMember(relation: .father, conditions: ["Heart disease"])
        let out = InsightsEngine.generate(InsightInput(family: [father]), now: now)
        XCTAssertTrue(out.contains { $0.kind == .riskFactor && $0.title.contains("Family history") })
    }

    func testEmptyInputProducesNoInsights() {
        XCTAssertTrue(InsightsEngine.generate(InsightInput(), now: now).isEmpty)
    }

    func testPHQ9SelfHarmSafetyFlag() {
        let screening = Screening(instrument: .phq9, takenAt: day(1),
                                  responses: [0, 0, 0, 0, 0, 0, 0, 0, 2],
                                  totalScore: 2, band: "Minimal")
        let out = InsightsEngine.generate(InsightInput(screenings: [screening]), now: now)
        XCTAssertTrue(out.contains { $0.severity == .severe })
    }

    func testInsightsSortedBySeverity() {
        let allergy = Allergy(substance: "Penicillin", severity: .severe)   // severe risk
        let father = FamilyMember(relation: .father, conditions: ["Diabetes"]) // moderate risk
        let out = InsightsEngine.generate(InsightInput(family: [father], allergies: [allergy]), now: now)
        XCTAssertEqual(out.first?.severity, .severe)
    }
}
