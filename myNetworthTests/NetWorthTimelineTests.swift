//
//  NetWorthTimelineTests.swift
//  myNetworthTests
//
//  The by-year chart on Home: which years it has, and what it shows around the chosen one.
//

import Foundation
import Testing
@testable import myNetworth

@MainActor
@Suite("Net worth timeline")
struct NetWorthTimelineTests {

    private func store(savings: [Int: Int]) throws -> TestStore {
        let store = try TestStore()
        for (year, amount) in savings {
            store.viewModel.addYear(year)
            store.addItem("Savings", amount, year: year, category: "Cash", asset: true)
        }
        return store
    }

    /// Recorded years from `first` through `last`, growing by 10 a year.
    private func timeline(_ first: Int, through last: Int) -> NetWorthTimeline {
        NetWorthTimeline(
            entries: (first...last).map { .init(year: $0, netWorth: ($0 - first + 1) * 10, kind: .recorded) },
            currentYear: last
        )
    }

    // MARK: Years

    @Test("No timeline without data")
    func emptyWithoutData() throws {
        let store = try TestStore()
        store.viewModel.addYear(thisYear)

        #expect(store.viewModel.netWorthTimeline == nil)
    }

    @Test("Estimates the next five years from the average yearly change")
    func estimatesFutureYears() throws {
        let store = try store(savings: [thisYear - 2: 10_000, thisYear - 1: 14_000, thisYear: 20_000])

        let timeline = try #require(store.viewModel.netWorthTimeline)

        #expect(timeline.currentYear == thisYear)
        #expect(timeline.entries.map(\.year) == Array((thisYear - 2)...(thisYear + 5)))
        #expect(timeline.entries.map(\.netWorth) == [10_000, 14_000, 20_000, 25_000, 30_000, 35_000, 40_000, 45_000])
        #expect(timeline.entries.map(\.kind) == Array(repeating: .recorded, count: 3) + Array(repeating: .estimated, count: 5))
    }

    @Test("A single year has nothing to estimate from")
    func singleYearHasNoEstimates() throws {
        let store = try store(savings: [thisYear: 20_000])

        let timeline = try #require(store.viewModel.netWorthTimeline)

        #expect(timeline.entries == [.init(year: thisYear, netWorth: 20_000, kind: .recorded)])
    }

    @Test("Future years the user filled in replace the estimates")
    func plannedYearsReplaceEstimates() throws {
        let store = try store(savings: [thisYear - 1: 10_000, thisYear: 20_000, thisYear + 1: 90_000])

        let timeline = try #require(store.viewModel.netWorthTimeline)

        #expect(timeline.currentYear == thisYear)
        #expect(timeline.entries.last == .init(year: thisYear + 1, netWorth: 90_000, kind: .planned))
        #expect(timeline.entries.count == 3)
    }

    @Test("With only future years filled in, the first of them is the current one")
    func onlyPlannedYears() throws {
        let store = try store(savings: [thisYear + 1: 5_000, thisYear + 2: 9_000])

        let timeline = try #require(store.viewModel.netWorthTimeline)

        #expect(timeline.currentYear == thisYear + 1)
        #expect(timeline.entries.map(\.kind) == [.planned, .planned])
    }

    // MARK: Changing Year

    @Test("Steps over years without data")
    func stepsOverGaps() {
        let timeline = NetWorthTimeline(
            entries: [
                .init(year: 2020, netWorth: 100, kind: .recorded),
                .init(year: 2023, netWorth: 150, kind: .recorded),
            ],
            currentYear: 2023
        )

        #expect(timeline.year(before: 2023) == 2020)
        #expect(timeline.year(after: 2020) == 2023)
        #expect(timeline.year(before: 2020) == nil)
        #expect(timeline.year(after: 2023) == nil)
        #expect(timeline.nearestYear(to: 2021.2) == 2020)
        #expect(timeline.nearestYear(to: 2022.1) == 2023)
    }

    @Test("Compares a year with the one before it")
    func changeSincePreviousEntry() {
        let timeline = NetWorthTimeline(
            entries: [
                .init(year: 2020, netWorth: -200, kind: .recorded),
                .init(year: 2023, netWorth: -150, kind: .recorded),
            ],
            currentYear: 2023
        )

        #expect(timeline.change(in: 2023) == .init(previousYear: 2020, amount: 50, percent: 25))
        #expect(timeline.change(in: 2020) == nil)
    }

    @Test("No percentage when the year before was zero")
    func changeFromZero() {
        let timeline = NetWorthTimeline(
            entries: [
                .init(year: 2024, netWorth: 0, kind: .recorded),
                .init(year: 2025, netWorth: 500, kind: .recorded),
            ],
            currentYear: 2025
        )

        #expect(timeline.change(in: 2025) == .init(previousYear: 2024, amount: 500, percent: nil))
    }

    // MARK: Visible Years

    @Test("Centers the chosen year, two years either side")
    func windowCentersYear() {
        #expect(timeline(2015, through: 2026).visibleYears(around: 2020) == 2018...2022)
    }

    @Test("Stops at the first and last years instead of showing empty space", arguments: [
        (2015, 2015...2019), (2016, 2015...2019), (2025, 2022...2026), (2026, 2022...2026),
    ])
    func windowStopsAtEnds(year: Int, expected: ClosedRange<Int>) {
        #expect(timeline(2015, through: 2026).visibleYears(around: year) == expected)
    }

    @Test("Shows every year when there are only a few")
    func windowShowsShortHistory() {
        #expect(timeline(2024, through: 2026).visibleYears(around: 2025) == 2024...2026)
    }

    @Test("Scales the amounts to the visible years, with room above and below")
    func amountRangeFitsVisibleYears() {
        let range = timeline(2015, through: 2026).amountRange(in: 2018...2022)

        // 2018 is 40 and 2022 is 80.
        #expect(range.lowerBound < 40 && range.lowerBound > 20)
        #expect(range.upperBound > 80 && range.upperBound < 100)
    }

    @Test("A flat or single amount still has a range to draw in")
    func amountRangeForOneYear() {
        let range = timeline(2026, through: 2026).amountRange(in: 2026...2026)

        #expect(range.lowerBound < 10)
        #expect(range.upperBound > 10)
    }
}
