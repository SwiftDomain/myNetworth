//
//  CategoryBreakdownTile.swift
//  myNetworth
//
//  Created by BeastMode on 12/26/25.
//

import SwiftUI
import Charts

// MARK: - Category Breakdown Tile

struct CategoryBreakdownTile: View {
    let yearData: YearlyData
    let type: ItemType
    var currencyCode: String = "USD"
    /// The color for a category name.
    let color: (String) -> Color

    private var categories: [(name: String, amount: Int)] {
        let totals = type == .asset ? yearData.assetCategoryTotal : yearData.liabilityCategoryTotal
        return totals
            .sorted { ($1.value, $0.key) < ($0.value, $1.key) }
            .map { (name: $0.key, amount: $0.value) }
    }

    private var percents: [Int] {
        CategoryShares.percents(categories.map(\.amount))
    }

    private var title: String {
        type == .asset ? "Assets by Category" : "Liabilities by Category"
    }

    private var total: Int {
        type == .asset ? yearData.assets : yearData.liabilities
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.headline)
                .foregroundStyle(Theme.textPrimary)

            if categories.isEmpty {
                Text("No \(type == .asset ? "assets" : "liabilities") recorded")
                    .foregroundStyle(Theme.textSecondary.opacity(0.8))
                    .font(.subheadline)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                VStack(spacing: 12) {
                    ForEach(Array(zip(categories, percents)), id: \.0.name) { category, percent in
                        CategoryRow(
                            name: category.name,
                            amount: category.amount,
                            total: total,
                            percent: percent,
                            color: color(category.name),
                            currencyCode: currencyCode
                        )
                    }
                }
            }
        }
        .padding()
        // Next to a taller tile, fills the same height.
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Theme.subtleBackground)
        .clipShape(.rect(cornerRadius: 16))
    }
}

// MARK: - Category Row

struct CategoryRow: View {
    let name: String
    let amount: Int
    let total: Int
    /// The share of the total to show, rounded so a year's shares add up to 100.
    let percent: Int
    let color: Color
    var currencyCode: String = "USD"

    private var percentage: Double {
        guard total > 0 else { return 0 }
        return Double(amount) / Double(total)
    }

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                HStack(spacing: 8) {
                    Circle()
                        .fill(color)
                        .frame(width: 8, height: 8)

                    Text(name)
                        .font(.subheadline)
                        .foregroundStyle(Theme.textPrimary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text(amount, format: .currency(code: currencyCode).precision(.fractionLength(0)))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(Theme.textPrimary)
                        .privateAmount()

                    Text("\(percent)%")
                        .font(.caption2)
                        .foregroundStyle(Theme.textSecondary.opacity(0.8))
                }
            }

            // Progress bar (replaced GeometryReader with scaleEffect)
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color.white.opacity(0.1))
                    .frame(height: 4)
                    .clipShape(.rect(cornerRadius: 2))

                Rectangle()
                    .fill(color)
                    .frame(height: 4)
                    .clipShape(.rect(cornerRadius: 2))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .scaleEffect(x: percentage, anchor: .leading)
            }
            .frame(height: 4)
        }
    }
}
