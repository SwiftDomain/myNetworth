//
//  NetWorthChangeLabel.swift
//  myNetworth
//

import SwiftUI

/// "↗ $26,850 (25.7%) since 2025"
struct NetWorthChangeLabel: View {
    let change: NetWorthTimeline.Change
    /// Estimates aren't gains or losses yet, so they aren't green or red.
    let isEstimate: Bool
    let currency: IntegerFormatStyle<Int>.Currency

    private var color: Color {
        if isEstimate { return Theme.textSecondary }
        return change.amount >= 0 ? Theme.positiveAmount : Theme.negativeAmount
    }

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: change.amount >= 0 ? "arrow.up.right" : "arrow.down.right")
                .accessibilityLabel(change.amount >= 0 ? "Up" : "Down")

            Text(abs(change.amount), format: currency)
                .privateAmount()

            if let percent = change.percent {
                Text("(\(abs(percent), format: .number.precision(.fractionLength(1)))%)")
            }

            Text("since \(String(change.previousYear))")
                .foregroundStyle(Theme.textSecondary)
        }
        .font(.subheadline)
        .foregroundStyle(color)
        .accessibilityElement(children: .combine)
    }
}
