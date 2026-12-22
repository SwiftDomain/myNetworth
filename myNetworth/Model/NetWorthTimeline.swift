//
//  NetWorthTimeline.swift
//  myNetworth
//

import Foundation

/// Net worth year by year, for the chart on Home: the years with data, then the years ahead.
struct NetWorthTimeline: Equatable {

    /// Where a year's number comes from.
    enum Kind {
        /// Added up from the year's balances.
        case recorded
        /// A future year the user has filled in.
        case planned
        /// Projected from the average yearly change so far.
        case estimated
    }

    struct Entry: Identifiable, Equatable {
        let year: Int
        let netWorth: Int
        let kind: Kind

        var id: Int { year }
    }

    /// How a year compares with the entry before it.
    struct Change: Equatable {
        let previousYear: Int
        let amount: Int
        /// Nil when the previous net worth was zero.
        let percent: Double?
    }

    /// How many years past the latest one are estimated.
    static let estimatedYears = 5
    /// How many years show on each side of the chosen one.
    private static let yearsEachSide = 2

    /// Oldest first, one per year. Years without data are left out.
    let entries: [Entry]
    /// The year Home starts on: the latest one that isn't in the future.
    let currentYear: Int

    // MARK: Changing Year

    func entry(for year: Int) -> Entry? {
        entries.first { $0.year == year }
    }

    func year(before year: Int) -> Int? {
        entries.last { $0.year < year }?.year
    }

    func year(after year: Int) -> Int? {
        entries.first { $0.year > year }?.year
    }

    /// The year closest to a position on the chart.
    func nearestYear(to position: Double) -> Int? {
        entries.min { abs(Double($0.year) - position) < abs(Double($1.year) - position) }?.year
    }

    func change(in year: Int) -> Change? {
        guard let entry = entry(for: year),
              let previous = entries.last(where: { $0.year < year }) else { return nil }
        let amount = entry.netWorth - previous.netWorth
        return Change(
            previousYear: previous.year,
            amount: amount,
            percent: previous.netWorth == 0 ? nil : Double(amount) / Double(abs(previous.netWorth)) * 100
        )
    }

    // MARK: Visible Years

    /// The years to show around `year`. It's in the middle, except near the first and last
    /// years, where the chart stops rather than showing empty space.
    func visibleYears(around year: Int) -> ClosedRange<Int> {
        guard let first = entries.first?.year, let last = entries.last?.year else { return year...year }
        let span = Self.yearsEachSide * 2
        guard last - first > span else { return first...last }
        let start = min(max(year - Self.yearsEachSide, first), last - span)
        return start...(start + span)
    }

    /// The amounts to show for `years`, with some room above and below the line.
    func amountRange(in years: ClosedRange<Int>) -> ClosedRange<Double> {
        let amounts = entries.filter { years.contains($0.year) }.map { Double($0.netWorth) }
        guard let lowest = amounts.min(), let highest = amounts.max() else { return 0...1 }
        // A flat line has no height of its own, so give it some to sit in the middle of.
        let height = highest > lowest ? highest - lowest : max(abs(highest), 1)
        let margin = height * 0.2
        return (lowest - margin)...(highest + margin)
    }
}
