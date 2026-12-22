//
//  WhatIfChart.swift
//  myNetworth
//

import SwiftUI
import Charts

/// The current path, dotted, and the same path with more saved each month.
struct WhatIfChart: View {
    let timeline: NetWorthTimeline
    let projection: NetWorthProjection
    let plan: SavingsPlan
    let years: Int

    private struct Point: Identifiable {
        let position: Double
        let current: Double
        let withSavings: Double
        var id: Double { position }
    }

    /// Enough steps for the growth to look like a curve.
    private var path: [Point] {
        let months = years * 12
        return stride(from: 0, through: months, by: max(months / 30, 1)).map { month in
            let current = Double(projection.baseNetWorth) + Double(projection.averageYearlyChange) * Double(month) / 12
            return Point(
                position: Double(projection.baseYear) + Double(month) / 12,
                current: current,
                withSavings: current + Double(plan.total(afterMonths: month))
            )
        }
    }

    /// The last few recorded years, for some background on how the path got here.
    private var history: [NetWorthTimeline.Entry] {
        timeline.entries.filter { $0.kind == .recorded && $0.year >= projection.baseYear - max(2, years * 2 / 5) }
    }

    private var endYear: Int { projection.baseYear + years }

    var body: some View {
        let path = path

        Chart {
            ForEach(history) { entry in
                LineMark(
                    x: .value("Year", Double(entry.year)),
                    y: .value("Net Worth", Double(entry.netWorth)),
                    series: .value("Line", "So far")
                )
                .foregroundStyle(Theme.link.opacity(0.6))
                .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            }

            if plan.extraPerMonth > 0 {
                ForEach(path) { point in
                    AreaMark(
                        x: .value("Year", point.position),
                        yStart: .value("Your path now", point.current),
                        yEnd: .value("With more saved", point.withSavings)
                    )
                    .foregroundStyle(Theme.positiveAmount.opacity(0.2))
                }

                ForEach(path) { point in
                    LineMark(
                        x: .value("Year", point.position),
                        y: .value("Net Worth", point.withSavings),
                        series: .value("Line", "With more saved")
                    )
                    .foregroundStyle(Theme.positiveAmount)
                    .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                }
            }

            ForEach(path) { point in
                LineMark(
                    x: .value("Year", point.position),
                    y: .value("Net Worth", point.current),
                    series: .value("Line", "Your path now")
                )
                .foregroundStyle(Theme.link)
                .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round, dash: [2, 7]))
            }

            if let end = path.last {
                PointMark(x: .value("Year", end.position), y: .value("Net Worth", end.withSavings))
                    .symbolSize(180)
                    .foregroundStyle(Theme.textPrimary)
            }
        }
        .chartLegend(.hidden)
        .chartXScale(domain: xScale)
        .chartYScale(domain: .automatic(includesZero: false))
        .chartYAxis(.hidden)
        .chartXAxis {
            AxisMarks(values: [projection.baseYear, projection.baseYear + years / 2, endYear].map(Double.init)) { value in
                AxisValueLabel(anchor: .top) {
                    if let year = value.as(Double.self).map({ Int($0) }) {
                        Text(String(year))
                            .font(.subheadline)
                            .fontWeight(year == endYear ? .bold : .regular)
                            .foregroundStyle(year == endYear ? Theme.textPrimary : Theme.textSecondary)
                            // Keeps the last year whole at the chart's edge.
                            .fixedSize()
                    }
                }
            }
        }
    }

    /// Leaves room on the right for the last year's dot and label.
    private var xScale: ClosedRange<Double> {
        let start = Double(history.first?.year ?? projection.baseYear)
        let end = Double(endYear)
        return start...(end + (end - start) * 0.07)
    }
}
