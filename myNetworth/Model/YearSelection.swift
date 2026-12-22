//
//  YearSelection.swift
//  myNetworth
//

/// The parts of a year, picked with the segmented control on the Year tab.
enum YearSection: String, CaseIterable, Identifiable {
    case summary = "Summary"
    case assets = "Assets"
    case liabilities = "Debts"
    case monthly = "Monthly"
    case all = "All"

    var id: Self { self }
}

/// What the Year tab shows. Kept outside the tab, so Home can open it on a year.
struct YearSelection {
    /// The chosen year, or nil to follow the current one.
    private(set) var year: Int?
    var section = YearSection.summary
    /// Goes up each time a year is opened, so the tab scrolls back to the top even when nothing else changed.
    private(set) var openCount = 0

    /// Switches year and stays on the same section.
    mutating func select(_ newYear: Int, currentYear: Int?) {
        // Back on the current year, follow it when a new one starts.
        year = newYear == currentYear ? nil : newYear
    }

    /// Goes to a section of a year, from the top.
    mutating func open(_ newYear: Int, _ newSection: YearSection, currentYear: Int?) {
        select(newYear, currentYear: currentYear)
        section = newSection
        openCount += 1
    }
}
