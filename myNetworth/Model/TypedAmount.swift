//
//  TypedAmount.swift
//  myNetworth
//

import Foundation

/// A whole amount being typed. `AmountField` adds the separators.
struct TypedAmount: Equatable {
    var text: String
    private let hidesZero: Bool

    init(_ value: Int?, hidesZero: Bool = false) {
        self.hidesZero = hidesZero
        text = Self.text(for: value, hidesZero: hidesZero)
    }

    /// Nil when nothing's been typed.
    var value: Int? {
        text.contains(where: \.isWholeNumber) ? SavingsPlan.amount(from: text) : nil
    }

    /// Rewrites the text with separators, leaving out anything that isn't part of the amount.
    mutating func addSeparators() {
        let formatted = Self.text(for: value, hidesZero: hidesZero)
        if formatted != text {
            text = formatted
        }
    }

    private static func text(for value: Int?, hidesZero: Bool) -> String {
        guard let value, !(hidesZero && value == 0) else { return "" }
        return value.formatted(.number)
    }
}
