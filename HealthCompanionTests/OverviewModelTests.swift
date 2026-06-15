import XCTest
@testable import HealthCompanion

final class OverviewModelTests: XCTestCase {
    let now = Date(timeIntervalSince1970: 1_700_000_000)

    func testCountsAndRiskSplit() {
        let activeMed = Medication(name: "A")
        let endedMed = Medication(name: "B", endDate: Date(timeIntervalSince1970: 1_600_000_000)) // past → inactive
        let model = OverviewModel(
            journal: [JournalEntry(timestamp: now)],
            moods: [MoodEntry(timestamp: now, valence: 0.5)],
            screenings: [],
            summaries: [],
            medications: [activeMed, endedMed],
            conditions: [Condition(name: "Asthma", status: .chronic)],
            family: [],
            allergies: [Allergy(substance: "Penicillin", severity: .severe)],
            now: now
        )
        XCTAssertEqual(model.activeMedCount, 1)
        XCTAssertEqual(model.conditionCount, 1)
        XCTAssertEqual(model.entriesThisWeek, 1)
        XCTAssertFalse(model.risk.isEmpty)           // severe allergy + chronic condition
        XCTAssertTrue(model.risk.allSatisfy { $0.kind == .riskFactor })
        XCTAssertTrue(model.forYou.allSatisfy { $0.kind != .riskFactor })
    }

    func testEmptyModelHasGuidanceSentence() {
        let model = OverviewModel(journal: [], moods: [], screenings: [], summaries: [],
                                  medications: [], conditions: [], family: [], allergies: [], now: now)
        XCTAssertTrue(model.summarySentence.contains("Start by adding"))
    }
}
