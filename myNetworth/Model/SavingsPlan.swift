//
//  SavingsPlan.swift
//  myNetworth
//

import Foundation

/// What if's question: this much more saved each month, growing at this yearly return.
///
/// The return applies only to the extra savings. The path they're added to is the average
/// yearly change so far, which already includes how the user's investments did.
struct SavingsPlan: Equatable {
    var extraPerMonth: Int
    /// A percentage, e.g. 11 for 11% a year, compounded monthly.
    var annualReturn: Double

    static let defaultAnnualReturn = 11.0
    static let annualReturnRange = 0.0...30.0
    /// Long enough for any real amount, short enough that decades of growth fit in an `Int`.
    private static let maximumAmountDigits = 12
    private static let maximumAmount = 999_999_999_999

    /// What the savings are worth after `months`, each month's going in at the end of it.
    func total(afterMonths months: Int) -> Int {
        let rate = annualReturn / 100 / 12
        let deposits = rate == 0 ? Double(months) : (pow(1 + rate, Double(months)) - 1) / rate
        return Int((Double(extraPerMonth) * deposits).rounded())
    }

    func contributed(afterMonths months: Int) -> Int {
        extraPerMonth * months
    }

    func growth(afterMonths months: Int) -> Int {
        total(afterMonths: months) - contributed(afterMonths: months)
    }

    /// Saves `amount` more a month, up to the largest amount that can be typed.
    mutating func add(_ amount: Int) {
        extraPerMonth = min(extraPerMonth + amount, Self.maximumAmount)
    }

    // MARK: Typing

    /// The amount in what's been typed, ignoring separators and symbols. Zero without digits.
    static func amount(from text: String) -> Int {
        let digits = text.compactMap(\.wholeNumberValue).prefix(maximumAmountDigits)
        return digits.reduce(0) { $0 * 10 + $1 }
    }

    /// The yearly return in what's been typed, or nil unless it's in `annualReturnRange`.
    static func rate(from text: String, locale: Locale = .current) -> Double? {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty,
              let rate = try? Double(trimmed, format: .number.locale(locale)),
              annualReturnRange.contains(rate) else { return nil }
        return rate
    }
}
