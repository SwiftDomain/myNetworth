//
//  CategoryShares.swift
//  myNetworth
//

nonisolated enum CategoryShares {
    /// Each amount's share of the total in whole percents, which always add up to 100.
    ///
    /// Rounding each one by itself can add up to 99 or 101. This rounds them all down, then gives
    /// the percents left over to the amounts that lost the most.
    static func percents(_ amounts: [Int]) -> [Int] {
        let total = amounts.reduce(0, +)
        guard total > 0 else { return amounts.map { _ in 0 } }

        let exact = amounts.map { Double($0) / Double(total) * 100 }
        var percents = exact.map { Int($0) }
        let leftOver = 100 - percents.reduce(0, +)
        let byAmountLost = exact.indices.sorted {
            (exact[$0] - Double(percents[$0]), $1) > (exact[$1] - Double(percents[$1]), $0)
        }
        for index in byAmountLost.prefix(max(leftOver, 0)) {
            percents[index] += 1
        }
        return percents
    }
}
