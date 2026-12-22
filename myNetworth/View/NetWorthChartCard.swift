//
//  NetWorthChartCard.swift
//  myNetworth
//

import SwiftUI
import Charts

/// The top of Home: the chosen year's net worth over a chart of every year. The chosen year is
/// bright and the years before and after it fade out. Years are changed with the drop-down or a tap
/// on the chart.
struct NetWorthChartCard: View {
    let timeline: NetWorthTimeline
    let selectedYear: Int
    let currencyCode: String
    /// When the current year's numbers were last changed.
    let lastUpdated: Date?
    let onSelect: (Int) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.redactionReasons) private var redactionReasons

    private var currency: IntegerFormatStyle<Int>.Currency {
        .currency(code: currencyCode).precision(.fractionLength(0))
    }

    private var entry: NetWorthTimeline.Entry? {
        timeline.entry(for: selectedYear)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Net Worth")
                    .font(.headline)
                    .foregroundStyle(Theme.textSecondary)
                Spacer()
                YearMenu(timeline: timeline, selectedYear: selectedYear, onSelect: select)
            }

            if let entry {
                Text(entry.netWorth, format: currency)
                    .font(.system(.largeTitle, design: .rounded, weight: .bold).scaled(by: 1.4))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .contentTransition(.numericText(value: Double(entry.netWorth)))
                    .privateAmount()

                if let change = timeline.change(in: selectedYear) {
                    NetWorthChangeLabel(change: change, isEstimate: entry.kind == .estimated, currency: currency)
                } else {
                    // Nothing to compare with. Also keeps the chart from moving up.
                    Text("Your first year")
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                }
            }

            NetWorthYearChart(timeline: timeline, selectedYear: selectedYear, onSelect: select)
                .frame(height: 240)
                // Larger year labels don't fit side by side.
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .padding(.top, 8)
                .accessibilityElement()
                .accessibilityLabel("Net worth by year")
                .accessibilityValue(accessibilityValue)
                .accessibilityAdjustableAction { direction in
                    switch direction {
                    case .increment: select(timeline.year(after: selectedYear))
                    case .decrement: select(timeline.year(before: selectedYear))
                    @unknown default: break
                    }
                }

            footnote
                .font(.caption)
                .foregroundStyle(Theme.textSecondary)
        }
    }

    /// Where the chosen year's number comes from.
    private var footnote: Text {
        switch entry?.kind {
        case .estimated:
            Text("Estimate, from your average yearly change so far")
        case .planned:
            Text("From the amounts you entered for \(String(selectedYear))")
        case .recorded, nil:
            if selectedYear == timeline.currentYear, let lastUpdated {
                Text("Updated \(lastUpdated, format: .relative(presentation: .named))")
            } else {
                Text("Your balances for \(String(selectedYear))")
            }
        }
    }

    private var accessibilityValue: String {
        guard let entry, !redactionReasons.contains(.privacy) else { return String(selectedYear) }
        let amount = entry.netWorth.formatted(currency)
        return entry.kind == .estimated
            ? String(localized: "\(String(selectedYear)), estimated \(amount)")
            : "\(String(selectedYear)), \(amount)"
    }

    private func select(_ year: Int?) {
        guard let year, year != selectedYear else { return }
        withAnimation(reduceMotion ? nil : .smooth(duration: 0.45)) {
            onSelect(year)
        }
    }
}

#Preview {
    @Previewable @State var year = 2026

    ZStack {
        Background(bgColor1: Theme.mainGradient1, bgColor2: Theme.mainGradient2)

        NetWorthChartCard(
            timeline: NetWorthTimeline(
                entries: [
                    .init(year: 2022, netWorth: 41_200, kind: .recorded),
                    .init(year: 2023, netWorth: 58_900, kind: .recorded),
                    .init(year: 2024, netWorth: 52_300, kind: .recorded),
                    .init(year: 2025, netWorth: 104_600, kind: .recorded),
                    .init(year: 2026, netWorth: 131_450, kind: .recorded),
                    .init(year: 2027, netWorth: 154_000, kind: .estimated),
                    .init(year: 2028, netWorth: 176_500, kind: .estimated),
                    .init(year: 2029, netWorth: 199_000, kind: .estimated),
                ],
                currentYear: 2026
            ),
            selectedYear: year,
            currencyCode: "USD",
            lastUpdated: .now
        ) { year = $0 }
        .padding()
    }
}
