//
//  CategoryChartView.swift
//  myNetworth
//

import Charts
import SwiftUI

/// A pie chart of a year's assets or debts by category.
struct CategoryChartView: View {
    /// The categories with their amounts, largest first.
    let data: [(String, Int)]
    let title: String
    var currencyCode: String = "USD"
    /// The color for a category name.
    let color: (String) -> Color

    var body: some View {
        if DeviceWording.current.isMac {
            macCard
        } else {
            card
        }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundStyle(Theme.textPrimary)
                .padding()

            if !data.isEmpty {
                pie(innerRadius: 0.5)
                    .scaledToFit()
                    .privateChart()
                    // The card is dark in every appearance, so keep the chart's legend light.
                    .environment(\.colorScheme, .dark)
            }
        }
        .padding()
        .background(Theme.cardBackground)
        .clipShape(.rect(cornerRadius: 16))
    }

    private func pie(innerRadius: Double) -> some View {
        Chart(data, id: \.0) { item in
            SectorMark(
                angle: .value("Amount", item.1),
                innerRadius: .ratio(innerRadius),
                angularInset: 2
            )
            .foregroundStyle(by: .value("Category", item.0))
        }
        .chartForegroundStyleScale(domain: data.map(\.0), range: data.map { color($0.0) })
    }

    // MARK: Mac

    /// As wide as a Mac window, the pie would be taller than the window. This keeps it small, with
    /// the amounts next to it, or below it in a narrow window.
    private var macCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.headline)
                .foregroundStyle(Theme.textPrimary)

            if !data.isEmpty {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 36) {
                        macPie
                        amounts
                            .frame(minWidth: 280, maxWidth: 420)
                    }
                    VStack(spacing: 24) {
                        macPie
                        amounts
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Theme.cardBackground)
        .clipShape(.rect(cornerRadius: 16))
    }

    private var macPie: some View {
        pie(innerRadius: 0.6)
            .chartLegend(.hidden)
            // The amounts next to it say the same.
            .accessibilityHidden(true)
            .frame(width: 240, height: 240)
            .overlay {
                VStack(spacing: 2) {
                    Text("Total")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                    Text(data.reduce(0) { $0 + $1.1 }, format: currency)
                        .font(.title3)
                        .bold()
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .privateAmount()
                }
                .frame(width: 130)
            }
    }

    private var amounts: some View {
        let percents = CategoryShares.percents(data.map(\.1))
        return VStack(spacing: 18) {
            ForEach(Array(zip(data, percents)), id: \.0.0) { item, percent in
                HStack(spacing: 10) {
                    Circle()
                        .fill(color(item.0))
                        .frame(width: 12, height: 12)
                    Text(item.0)
                        .foregroundStyle(Theme.textPrimary)
                    Spacer()
                    Text(item.1, format: currency)
                        .fontWeight(.semibold)
                        .foregroundStyle(Theme.textPrimary)
                        .privateAmount()
                    Text("\(percent)%")
                        .foregroundStyle(Theme.textSecondary)
                        .frame(minWidth: 48, alignment: .trailing)
                }
            }
        }
    }

    private var currency: IntegerFormatStyle<Int>.Currency {
        .currency(code: currencyCode).precision(.fractionLength(0))
    }
}

#Preview {
    CategoryChartView(
        data: [("Car", 50), ("Credit Card", 50), ("House", 30), ("Jewelry", 30)],
        title: "Test Title",
        color: { ["Car": .orange, "Credit Card": .red, "House": .green][$0] ?? .gray }
    )
}
