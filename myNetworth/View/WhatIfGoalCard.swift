//
//  WhatIfGoalCard.swift
//  myNetworth
//

import SwiftUI

/// How much sooner the goal featured on Home is reached with more saved.
struct WhatIfGoalCard: View {
    let title: String
    let forecast: GoalForecast
    let plan: SavingsPlan
    let currency: IntegerFormatStyle<Int>.Currency

    var body: some View {
        let monthsNow = forecast.monthsToReach()
        let months = forecast.monthsToReach(with: plan)

        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "target")
                    .foregroundStyle(Theme.link)
                    .accessibilityHidden(true)
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Text(forecast.target, format: currency)
                    .font(.subheadline)
                    .foregroundStyle(Theme.textSecondary)
                    .privateAmount()
            }

            if let months {
                if let monthsNow, monthsNow > months {
                    Text("\(date(after: monthsNow)) → \(Text(date(after: months)).foregroundStyle(Theme.textPrimary))")
                        .foregroundStyle(Theme.textSecondary)
                        .accessibilityLabel("\(date(after: months)) instead of \(date(after: monthsNow))")
                    Text(sooner(by: monthsNow - months))
                        .foregroundStyle(Theme.positiveAmount)
                } else {
                    Text("Around \(date(after: months))")
                        .foregroundStyle(Theme.textPrimary)
                    if monthsNow == nil {
                        Text("Your path now doesn't get there")
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
            } else {
                Text("Not reached on this path")
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .font(.subheadline)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Theme.cardBackground)
        .clipShape(.rect(cornerRadius: 16))
    }

    private func date(after months: Int) -> String {
        let date = Calendar.current.date(byAdding: .month, value: months, to: .now) ?? .now
        return date.formatted(.dateTime.month(.abbreviated).year())
    }

    private func sooner(by months: Int) -> String {
        months == 1 ? String(localized: "1 month sooner") : String(localized: "\(months) months sooner")
    }
}
