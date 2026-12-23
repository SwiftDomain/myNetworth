//
//  CategorySharesTests.swift
//  myNetworthTests
//
//  The percentages next to the categories of a year.
//

import Testing
@testable import myNetworth

@Suite("Category shares")
struct CategorySharesTests {

    @Test("Rounds to the nearest percent")
    func roundsToTheNearestPercent() {
        #expect(CategoryShares.percents([107_500, 51_000]) == [68, 32])
        #expect(CategoryShares.percents([33_500, 5_000]) == [87, 13])
    }

    @Test("Always adds up to 100", arguments: [
        [1, 1, 1],
        [1, 1, 1, 1, 1, 1],
        [125, 125, 125, 625],
        [335, 335, 330],
        [999, 1],
        [42],
    ])
    func alwaysAddsUpTo100(amounts: [Int]) {
        #expect(CategoryShares.percents(amounts).reduce(0, +) == 100)
    }

    @Test("Gives the leftover percent to the amount closest to it")
    func givesTheLeftoverPercentToTheAmountClosestToIt() {
        // 16.6, 16.7 and 66.7 percent: the last two are the closest to the next percent.
        #expect(CategoryShares.percents([166, 167, 667]) == [16, 17, 67])
    }

    @Test("Has no shares without amounts")
    func hasNoSharesWithoutAmounts() {
        #expect(CategoryShares.percents([]) == [])
        #expect(CategoryShares.percents([0, 0]) == [0, 0])
    }
}
