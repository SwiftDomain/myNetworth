//
//  YearTabTests.swift
//  myNetworthTests
//
//  Which year the Year tab shows.
//

import Testing
@testable import myNetworth

@MainActor
@Suite("Year tab")
struct YearTabTests {

    @Test("Opens on this year")
    func opensOnThisYear() throws {
        let store = try TestStore()
        let viewModel = store.viewModel
        [thisYear - 2, thisYear, thisYear + 1].forEach { viewModel.addYear($0) }

        #expect(viewModel.shownYear(selected: nil) == thisYear)
    }

    @Test("Opens on the latest past year when this year is missing")
    func opensOnTheLatestPastYearWhenThisYearIsMissing() throws {
        let store = try TestStore()
        let viewModel = store.viewModel
        [thisYear - 3, thisYear - 1, thisYear + 1].forEach { viewModel.addYear($0) }

        #expect(viewModel.shownYear(selected: nil) == thisYear - 1)
    }

    @Test("Opens on the earliest planned year when all are ahead")
    func opensOnTheEarliestPlannedYearWhenAllAreAhead() throws {
        let store = try TestStore()
        let viewModel = store.viewModel
        [thisYear + 1, thisYear + 3].forEach { viewModel.addYear($0) }

        #expect(viewModel.shownYear(selected: nil) == thisYear + 1)
    }

    @Test("Shows the chosen year")
    func showsTheChosenYear() throws {
        let store = try TestStore()
        let viewModel = store.viewModel
        [thisYear - 4, thisYear].forEach { viewModel.addYear($0) }

        #expect(viewModel.shownYear(selected: thisYear - 4) == thisYear - 4)
    }

    @Test("Goes back to this year when the chosen year is deleted")
    func goesBackToThisYearWhenTheChosenYearIsDeleted() throws {
        let store = try TestStore()
        let viewModel = store.viewModel
        [thisYear - 4, thisYear].forEach { viewModel.addYear($0) }
        viewModel.deleteYear(thisYear - 4)

        #expect(viewModel.shownYear(selected: thisYear - 4) == thisYear)
    }

    @Test("Shows nothing without years")
    func showsNothingWithoutYears() throws {
        let store = try TestStore()
        let viewModel = store.viewModel

        #expect(viewModel.shownYear(selected: nil) == nil)
        #expect(viewModel.shownYear(selected: thisYear) == nil)
    }
}
