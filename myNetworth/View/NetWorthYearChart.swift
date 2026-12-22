//
//  NetWorthYearChart.swift
//  myNetworth
//

import SwiftUI
import Charts

/// Net worth by year, with the chosen year bright and the years around it fading out. Estimated
/// years are dashed.
struct NetWorthYearChart: View {
    let timeline: NetWorthTimeline
    let selectedYear: Int
    let onSelect: (Int?) -> Void

    private var visibleYears: ClosedRange<Int> {
        timeline.visibleYears(around: selectedYear)
    }

    /// Leaves room for the first and last years' dots and labels.
    private var yearScale: ClosedRange<Double> {
        (Double(visibleYears.lowerBound) - 0.4)...(Double(visibleYears.upperBound) + 0.4)
    }

    private var solidEntries: [NetWorthTimeline.Entry] {
        timeline.entries.filter { $0.kind != .estimated }
    }

    /// The estimated years, joined to the last real one.
    private var estimatedEntries: [NetWorthTimeline.Entry] {
        let estimates = timeline.entries.filter { $0.kind == .estimated }
        return estimates.isEmpty ? [] : Array(solidEntries.suffix(1)) + estimates
    }

    var body: some View {
        let amounts = timeline.amountRange(in: visibleYears)

        Chart {
            ForEach(timeline.entries) { entry in
                AreaMark(
                    x: .value("Year", Double(entry.year)),
                    yStart: .value("Bottom", amounts.lowerBound),
                    yEnd: .value("Net Worth", Double(entry.netWorth))
                )
                .foregroundStyle(Theme.link.opacity(0.15))
            }

            RuleMark(x: .value("Year", Double(selectedYear)))
                .foregroundStyle(Theme.textPrimary.opacity(0.25))
                .lineStyle(StrokeStyle(lineWidth: 1))

            ForEach(solidEntries) { entry in
                LineMark(
                    x: .value("Year", Double(entry.year)),
                    y: .value("Net Worth", Double(entry.netWorth)),
                    series: .value("Line", "Balances")
                )
                .foregroundStyle(Theme.link)
                .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            }

            ForEach(estimatedEntries) { entry in
                LineMark(
                    x: .value("Year", Double(entry.year)),
                    y: .value("Net Worth", Double(entry.netWorth)),
                    series: .value("Line", "Estimate")
                )
                .foregroundStyle(Theme.link)
                .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round, dash: [2, 7]))
            }

            ForEach(timeline.entries) { entry in
                PointMark(
                    x: .value("Year", Double(entry.year)),
                    y: .value("Net Worth", Double(entry.netWorth))
                )
                .symbolSize(entry.year == selectedYear ? 180 : 50)
                .foregroundStyle(entry.year == selectedYear ? Theme.textPrimary : Theme.link)
            }
        }
        .chartLegend(.hidden)
        .chartXScale(domain: yearScale)
        .chartYScale(domain: amounts)
        .chartYAxis(.hidden)
        .chartXAxis {
            AxisMarks(values: timeline.entries.map(\.year).filter(visibleYears.contains).map(Double.init)) { value in
                AxisValueLabel(centered: false, anchor: .top) {
                    if let year = value.as(Double.self).map({ Int($0) }) {
                        Text(String(year))
                            .font(.subheadline)
                            .fontWeight(year == selectedYear ? .bold : .regular)
                            .foregroundStyle(year == selectedYear ? Theme.textPrimary : Theme.textSecondary)
                    }
                }
            }
        }
        .chartPlotStyle { plot in
            // Also hides the years outside the scale, which the chart would draw past its edges.
            plot.mask { fade }
        }
        .chartGesture { chart in
            SpatialTapGesture()
                .onEnded { tap in
                    guard let position = chart.value(atX: tap.location.x, as: Double.self) else { return }
                    onSelect(timeline.nearestYear(to: position))
                }
        }
    }

    /// Opaque at the chosen year, fading toward both sides.
    private var fade: LinearGradient {
        let center = (Double(selectedYear) - yearScale.lowerBound) / (yearScale.upperBound - yearScale.lowerBound)
        return LinearGradient(
            stops: [
                .init(color: .black.opacity(0.1), location: 0),
                .init(color: .black.opacity(0.5), location: 0.25),
                .init(color: .black, location: 0.4),
                .init(color: .black, location: 0.6),
                .init(color: .black.opacity(0.5), location: 0.75),
                .init(color: .black.opacity(0.1), location: 1),
            ],
            startPoint: UnitPoint(x: center - 0.5, y: 0.5),
            endPoint: UnitPoint(x: center + 0.5, y: 0.5)
        )
    }
}
