//
//  GoalForecast.swift
//  myNetworth
//

import Foundation

/// When a net worth or assets goal is reached on the current path, and with more saved.
struct GoalForecast: Equatable {
    let current: Int
    let target: Int
    /// The average monthly change over every year so far, like the dotted line on the charts.
    let averageChangePerMonth: Double

    /// Past this, a date says nothing useful.
    private static let maximumMonths = 100 * 12

    /// Whole months until the goal is reached, or nil if it isn't within 100 years.
    func monthsToReach(with plan: SavingsPlan? = nil) -> Int? {
        (0...Self.maximumMonths).first { months in
            let path = Double(current) + averageChangePerMonth * Double(months)
            return path + Double(plan?.total(afterMonths: months) ?? 0) >= Double(target)
        }
    }
}
