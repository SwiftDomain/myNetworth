//
//  YearMenu.swift
//  myNetworth
//

import SwiftUI

/// A year as a drop-down. Years with balances come first, newest to oldest, so older ones are quick
/// to reach; any years ahead on Home's chart are at the bottom.
struct YearMenu: View {
    private let years: [Int]
    private let planned: [Int]
    private let estimated: [Int]
    private let selectedYear: Int
    private let font: Font
    private let onSelect: (Int) -> Void

    /// Every year on Home's chart.
    init(timeline: NetWorthTimeline, selectedYear: Int, onSelect: @escaping (Int) -> Void) {
        func years(_ kind: NetWorthTimeline.Kind) -> [Int] {
            timeline.entries.filter { $0.kind == kind }.map(\.year)
        }
        self.years = years(.recorded).reversed()
        planned = years(.planned)
        estimated = years(.estimated)
        self.selectedYear = selectedYear
        font = .title3
        self.onSelect = onSelect
    }

    /// The years given, in their order.
    init(years: [Int], selectedYear: Int, font: Font, onSelect: @escaping (Int) -> Void) {
        self.years = years
        planned = []
        estimated = []
        self.selectedYear = selectedYear
        self.font = font
        self.onSelect = onSelect
    }

    var body: some View {
        Menu {
            YearMenuItems(years: years, selectedYear: selectedYear, onSelect: onSelect)

            if !planned.isEmpty {
                Section("Planned") {
                    YearMenuItems(years: planned, selectedYear: selectedYear, onSelect: onSelect)
                }
            }

            if !estimated.isEmpty {
                Section("Estimates") {
                    YearMenuItems(years: estimated, selectedYear: selectedYear, onSelect: onSelect)
                }
            }
        } label: {
            HStack(spacing: 8) {
                Text(String(selectedYear))
                    .font(font.bold().monospacedDigit())
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                    .fixedSize()
                Image(systemName: "chevron.down")
                    .font(.subheadline.bold())
                    .foregroundStyle(Theme.link)
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 44)
            .background(Theme.cardBackground, in: .capsule)
        }
        // Leaves room for what sits beside it when the text is very large.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        // Newest first even when the menu opens upward.
        .menuOrder(.fixed)
        .accessibilityLabel("Year")
        .accessibilityValue(String(selectedYear))
    }
}

private struct YearMenuItems: View {
    let years: [Int]
    let selectedYear: Int
    let onSelect: (Int) -> Void

    var body: some View {
        ForEach(years, id: \.self) { year in
            Button {
                onSelect(year)
            } label: {
                if year == selectedYear {
                    Label(String(year), systemImage: "checkmark")
                } else {
                    Text(String(year))
                }
            }
        }
    }
}
