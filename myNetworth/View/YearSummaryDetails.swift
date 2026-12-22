//
//  YearSummaryDetails.swift
//  myNetworth
//

import SwiftUI
import Charts

/// What changed in a year, its categories and a chart, below the totals on a summary.
struct YearSummaryDetails: View {
    var viewModel: NetWorthViewModel
    let year: Int

    private var yearData: YearlyData {
        viewModel.getYearData(for: year)
    }

    var body: some View {
        VStack(spacing: 20) {
            // What Changed (shown when an earlier year has data)
            WhatChangedCard(viewModel: viewModel, year: year)

            // Assets Breakdown
            CategoryBreakdownTile(
                yearData: yearData,
                type: .asset,
                currencyCode: viewModel.currencyCode,
                color: { viewModel.color(forCategory: $0, type: .asset) }
            )

            // Liabilities Breakdown
            CategoryBreakdownTile(
                yearData: yearData,
                type: .liability,
                currencyCode: viewModel.currencyCode,
                color: { viewModel.color(forCategory: $0, type: .liability) }
            )

            // Financial Overview Chart
            VStack(alignment: .leading, spacing: 12) {
                Text("Financial Overview")
                    .font(.headline)
                    .foregroundStyle(Theme.textPrimary)

                Chart {
                    BarMark(
                        x: .value("Type", "Assets"),
                        y: .value("Amount", yearData.assets)
                    )
                    .foregroundStyle(Theme.positiveAmount)

                    BarMark(
                        x: .value("Type", "Liabilities"),
                        y: .value("Amount", yearData.liabilities)
                    )
                    .foregroundStyle(Theme.negativeAmount)
                }
                .frame(height: 250)
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisGridLine()
                            .foregroundStyle(.white.opacity(0.2))
                        AxisValueLabel {
                            if let intValue = value.as(Int.self) {
                                Text(formatNumber(intValue))
                                    .foregroundStyle(.white)
                                    .font(.caption2)
                            }
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks { _ in
                        AxisValueLabel()
                            .foregroundStyle(.white)
                    }
                }
                .privateChartAxis()
            }
            .padding()
            .background(Theme.subtleBackground)
            .clipShape(.rect(cornerRadius: 16))
        }
    }
}
