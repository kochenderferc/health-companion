import XCTest
@testable import HealthCompanion

final class ScreeningTests: XCTestCase {
    func testPHQ9Bands() {
        XCTAssertEqual(ScreeningDefinition.phq9.band(3), "Minimal")
        XCTAssertEqual(ScreeningDefinition.phq9.band(7), "Mild")
        XCTAssertEqual(ScreeningDefinition.phq9.band(12), "Moderate")
        XCTAssertEqual(ScreeningDefinition.phq9.band(17), "Moderately severe")
        XCTAssertEqual(ScreeningDefinition.phq9.band(25), "Severe")
    }

    func testGAD7Bands() {
        XCTAssertEqual(ScreeningDefinition.gad7.band(4), "Minimal")
        XCTAssertEqual(ScreeningDefinition.gad7.band(7), "Mild")
        XCTAssertEqual(ScreeningDefinition.gad7.band(11), "Moderate")
        XCTAssertEqual(ScreeningDefinition.gad7.band(18), "Severe")
    }

    func testMaxScores() {
        XCTAssertEqual(ScreeningDefinition.phq9.maxScore, 27)
        XCTAssertEqual(ScreeningDefinition.gad7.maxScore, 21)
    }

    func testQuestionCounts() {
        XCTAssertEqual(ScreeningDefinition.phq9.questions.count, 9)
        XCTAssertEqual(ScreeningDefinition.gad7.questions.count, 7)
        XCTAssertEqual(ScreeningDefinition.phq9.safetyItemIndex, 8)
        XCTAssertNil(ScreeningDefinition.gad7.safetyItemIndex)
    }
}
