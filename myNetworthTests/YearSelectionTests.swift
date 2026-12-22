//
//  YearSelectionTests.swift
//  myNetworthTests
//
//  Opening the Year tab from Home, and switching years on it.
//

import Testing
@testable import myNetworth

@Suite("Year selection")
struct YearSelectionTests {

    @Test("Opens another year on the section asked for")
    func opensAnotherYear() {
        var selection = YearSelection()
        selection.section = .liabilities
        selection.open(2023, .assets, currentYear: 2026)

        #expect(selection.year == 2023)
        #expect(selection.section == .assets)
    }

    @Test("Opening the current year follows it when a new one starts")
    func openingTheCurrentYearFollowsIt() {
        var selection = YearSelection()
        selection.open(2023, .summary, currentYear: 2026)
        selection.open(2026, .summary, currentYear: 2026)

        #expect(selection.year == nil)
    }

    @Test("Opening the same year again still counts, to go back to the top")
    func openingTheSameYearAgainCounts() {
        var selection = YearSelection()
        selection.open(2023, .summary, currentYear: 2026)
        let count = selection.openCount
        selection.open(2023, .summary, currentYear: 2026)

        #expect(selection.openCount == count + 1)
    }

    @Test("Choosing a year in the drop-down keeps the section and the scroll position")
    func selectingKeepsTheSection() {
        var selection = YearSelection()
        selection.section = .monthly
        selection.select(2024, currentYear: 2026)

        #expect(selection.year == 2024)
        #expect(selection.section == .monthly)
        #expect(selection.openCount == 0)
    }
}
