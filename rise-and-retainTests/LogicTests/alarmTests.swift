//
//  alarmTests.swift
//  rise-and-retain
//
//  Created by Dillon Aldrich on 1/31/26.
//

import XCTest
@testable import rise_and_retain

final class AlarmTimeTests: XCTestCase {

    func testAMBeforePM() {
        let morning = AlarmTime(hour: 9, minute: 0, meridiem: .AM)
        let evening = AlarmTime(hour: 9, minute: 0, meridiem: .PM)

        XCTAssertTrue(morning < evening)
    }

    func testMinuteComparison() {
        let early = AlarmTime(hour: 7, minute: 15, meridiem: .AM)
        let late = AlarmTime(hour: 7, minute: 45, meridiem: .PM)

        XCTAssertTrue(early < late)
    }

    func testNoonEdgeCase() {
        let elevenAM = AlarmTime(hour: 11, minute: 59, meridiem: .AM)
        let noon = AlarmTime(hour: 12, minute: 0, meridiem: .PM)

        XCTAssertTrue(elevenAM < noon)
    }

    func testMidnightEdgeCase() {
        let midnight = AlarmTime(hour: 12, minute: 0, meridiem: .AM)
        let oneAM = AlarmTime(hour: 1, minute: 0, meridiem: .AM)

        XCTAssertTrue(midnight < oneAM)
    }

    func testSameTimeIsNotLess() {
        let a = AlarmTime(hour: 8, minute: 30, meridiem: .AM)
        let b = AlarmTime(hour: 8, minute: 30, meridiem: .AM)

        XCTAssertFalse(a < b)
    }
}
