//
//  YearCard.swift
//  myNetworth
//
//  Created by BeastMode on 12/5/25.
//

import SwiftUI
import SwiftData
import Charts

// MARK: - Year Card

struct YearCard: View {

    var viewModel: NetWorthViewModel
    let year: Int
    let data: YearlyData
    var isSelected = false

    private var yearAssets: [FinancialItem] {
        viewModel.assets.filter { $0.year == year }
    }

    private var yearLiabilities: [FinancialItem] {
        viewModel.liabilities.filter { $0.year == year }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "calendar")
                    .font(.title2)
                    .foregroundStyle(.blue.opacity(0.8))

                Spacer()

                Text("\(year, format: .number.grouping(.never))")
                    .font(.title)
                    .bold()
                    .foregroundStyle(.blue)
            }

            Divider()
                .background(Color.white.opacity(0.3))

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Net Worth")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                    Spacer()
                }

                Text(data.netWorth, format: .currency(code: viewModel.currencyCode).precision(.fractionLength(0)))
                    .font(.title2)
                    .bold()
                    .foregroundStyle(data.netWorth >= 0 ? Theme.positiveAmount : Theme.negativeAmount)
                    .privateAmount()

                // Percentage change badge
                if let change = viewModel.percentageChange(for: year) {
                    HStack(spacing: 4) {
                        Image(systemName: change >= 0 ? "arrow.up.right" : "arrow.down.right")
                        Text(abs(change), format: .number.precision(.fractionLength(1)))
                        Text("%")
                    }
                    .font(.caption2)
                    .foregroundStyle(change >= 0 ? Theme.positiveAmount : Theme.negativeAmount)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background((change >= 0 ? Theme.positiveAmount : Theme.negativeAmount).opacity(0.2))
                    .clipShape(.rect(cornerRadius: 6))
                }
            }

            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(yearAssets.count) Assets")
                        .font(.caption2)
                        .foregroundStyle(Theme.textPrimary)

                    Text(data.assets, format: .currency(code: viewModel.currencyCode).precision(.fractionLength(0)))
                        .font(.caption2)
                        .foregroundStyle(Theme.positiveAmount)
                        .privateAmount()
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(yearLiabilities.count) Liabilities")
                        .font(.caption2)
                        .foregroundStyle(Theme.textPrimary)

                    Text(data.liabilities, format: .currency(code: viewModel.currencyCode).precision(.fractionLength(0)))
                        .font(.caption2)
                        .foregroundStyle(Theme.negativeAmount)
                        .privateAmount()
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Theme.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(isSelected ? Theme.link : Theme.cardBorder, lineWidth: isSelected ? 2 : 1)
                )
        )
    }
}

// MARK: - Add Year View

struct AddYearView: View {

    var viewModel: NetWorthViewModel
    @Binding var newYear: Int
    var onYearAdded: ((Int) -> Void)?
    @Environment(\.dismiss) private var dismiss
    @State private var startFromPreviousYear = true

    /// The year the new year can start from, if any.
    private var sourceYear: Int? {
        viewModel.years.contains(newYear) ? nil : viewModel.carryForwardSource(for: newYear)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.1, blue: 0.2)
                    .ignoresSafeArea()

                VStack(spacing: 30) {
                    Image(systemName: "calendar.badge.plus")
                        .font(.system(size: 80))
                        .foregroundStyle(.blue.opacity(0.8))

                    Text("Add New Year")
                        .font(.title)
                        .bold()
                        .foregroundStyle(Theme.textPrimary)

                    VStack(spacing: 16) {
                        ScrollableYearPicker(newYear: $newYear)

                        if viewModel.years.contains(newYear) {
                            HStack {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundStyle(.orange)
                                Text("This year already exists")
                                    .font(.caption)
                                    .foregroundStyle(.orange)
                            }
                        }

                        if let sourceYear {
                            let itemCount = viewModel.latestEntries(in: sourceYear).count
                            Toggle(isOn: $startFromPreviousYear) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Start with \(String(sourceYear))'s items")
                                        .font(.headline)
                                        .foregroundStyle(Theme.textPrimary)
                                    Text("Copies \(itemCount) \(itemCount == 1 ? "item" : "items") at their latest amounts, so you only update what changed.")
                                        .font(.caption)
                                        .foregroundStyle(Theme.textSecondary)
                                }
                            }
                            .tint(.blue)
                            .padding()
                            .background(Theme.cardBackground)
                            .clipShape(.rect(cornerRadius: 12))
                        }
                    }
                    .padding(.horizontal)

                    Spacer()

                    Button {
                        let yearToAdd = newYear
                        let copyFrom = startFromPreviousYear ? sourceYear : nil
                        viewModel.addYear(yearToAdd, copyingItemsFrom: copyFrom)
                        dismiss()
                        onYearAdded?(yearToAdd)
                    } label: {
                        Text("Add Year")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [.blue, .blue.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(.rect(cornerRadius: 12))
                    }
                    .disabled(viewModel.years.contains(newYear))
                    .opacity(viewModel.years.contains(newYear) ? 0.5 : 1)
                    .padding(.horizontal)
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(.blue)
                }
            }
        }
    }
}

// MARK: - Scrollable Year Picker

struct ScrollableYearPicker: View {

    @Binding var newYear: Int

    private let years: [Int] = {
        let currentYear = Calendar.current.component(.year, from: Date())
        return Array((currentYear - 20)...(currentYear + 10))
    }()

    var body: some View {
        VStack(spacing: 24) {
            Text("\(newYear)")
                .font(.largeTitle)
                .bold()
                .foregroundStyle(.blue)

            ScrollViewReader { proxy in
                ScrollView(.horizontal) {
                    HStack(spacing: 12) {
                        ForEach(years, id: \.self) { year in
                            Button {
                                withAnimation {
                                    newYear = year
                                }
                            } label: {
                                Text(String(year))
                                    .font(.headline)
                                    .foregroundStyle(newYear == year ? .white : .gray)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(newYear == year ? Color.blue : Color.clear)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 10)
                                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                            )
                                    )
                            }
                            .id(year)
                        }
                    }
                    .padding()
                }
                .scrollIndicators(.hidden)
                .onAppear {
                    proxy.scrollTo(newYear, anchor: .center)
                }
            }
        }
    }
}

// MARK: - Monthly Breakdown

/// A year month by month, for a screen that scrolls.
struct MonthlyBreakdownContent: View {

    var viewModel: NetWorthViewModel
    let year: Int

    private var data: [MonthlyBalance] {
        viewModel.monthlyData(for: year)
    }

    /// The last month with entries, whose balances are the year's latest.
    private var latest: MonthlyBalance? {
        data.last { $0.hasEntries }
    }

    var body: some View {
        VStack(spacing: 20) {
            if let latest {
                // Latest balances. Balances aren't added up across months: each month
                // already includes every account at its latest amount.
                VStack(alignment: .leading, spacing: 8) {
                    Text("Latest Balances")
                        .font(.headline)
                        .foregroundStyle(Theme.textPrimary)

                    Text("As of \(Calendar.current.monthSymbols[latest.month - 1])")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)

                    HStack {
                        VStack(alignment: .leading) {
                            Text("Total Assets")
                                .font(.caption)
                                .foregroundStyle(Theme.textSecondary)
                            Text(latest.assets, format: .currency(code: viewModel.currencyCode).precision(.fractionLength(0)))
                                .bold()
                                .foregroundStyle(Theme.positiveAmount)
                                .privateAmount()
                        }

                        Spacer()

                        VStack(alignment: .trailing) {
                            Text("Total Liabilities")
                                .font(.caption)
                                .foregroundStyle(Theme.textSecondary)
                            Text(latest.liabilities, format: .currency(code: viewModel.currencyCode).precision(.fractionLength(0)))
                                .bold()
                                .foregroundStyle(Theme.negativeAmount)
                                .privateAmount()
                        }
                    }

                    Divider().background(Color.white.opacity(0.3))

                    HStack {
                        Text("Net Worth")
                            .font(.caption)
                            .foregroundStyle(Theme.textSecondary)
                        Spacer()
                        Text(latest.netWorth, format: .currency(code: viewModel.currencyCode).precision(.fractionLength(0)))
                            .bold()
                            .foregroundStyle(latest.netWorth >= 0 ? Theme.positiveAmount : Theme.negativeAmount)
                            .privateAmount()
                    }
                }
                .padding()
                .background(Theme.cardBackground)
                .clipShape(.rect(cornerRadius: 12))

                // Monthly Trend Chart
                VStack(alignment: .leading, spacing: 12) {
                    Text("Monthly Net Worth Trend")
                        .font(.headline)
                        .foregroundStyle(Theme.textPrimary)

                    let chartData = data.filter(\.hasEntries)
                    if !chartData.isEmpty {
                        Chart(chartData, id: \.month) { item in
                            LineMark(
                                x: .value("Month", Calendar.current.shortMonthSymbols[item.month - 1]),
                                y: .value("Net Worth", item.netWorth)
                            )
                            .foregroundStyle(.blue)

                            PointMark(
                                x: .value("Month", Calendar.current.shortMonthSymbols[item.month - 1]),
                                y: .value("Net Worth", item.netWorth)
                            )
                            .foregroundStyle(.blue)
                        }
                        .frame(height: 200)
                        .chartYAxis {
                            AxisMarks(position: .leading) { value in
                                AxisGridLine()
                                    .foregroundStyle(.white.opacity(0.2))
                                AxisValueLabel()
                                    .foregroundStyle(.white)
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
                }
                .padding()
                .background(Theme.cardBackground)
                .clipShape(.rect(cornerRadius: 12))
            }

            // Monthly Breakdown List
            VStack(alignment: .leading, spacing: 12) {
                Text("Monthly Breakdown")
                    .font(.headline)
                    .foregroundStyle(Theme.textPrimary)

                ForEach(data, id: \.month) { item in
                    let monthName = Calendar.current.monthSymbols[item.month - 1]
                    let hasData = item.hasEntries

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(monthName)
                                .font(.subheadline)
                                .bold()
                                .foregroundStyle(Theme.textPrimary)

                            Spacer()

                            if hasData {
                                Text(item.netWorth, format: .currency(code: viewModel.currencyCode).precision(.fractionLength(0)))
                                    .font(.subheadline)
                                    .bold()
                                    .foregroundStyle(item.netWorth >= 0 ? Theme.positiveAmount : Theme.negativeAmount)
                                    .privateAmount()
                            } else {
                                Text("No data")
                                    .font(.caption)
                                    .foregroundStyle(Theme.textSecondary)
                            }
                        }

                        if hasData {
                            HStack {
                                Text("A: \(item.assets, format: .currency(code: viewModel.currencyCode).precision(.fractionLength(0)))")
                                    .font(.caption)
                                    .foregroundStyle(Theme.positiveAmount)
                                    .privateAmount()

                                Spacer()

                                Text("L: \(item.liabilities, format: .currency(code: viewModel.currencyCode).precision(.fractionLength(0)))")
                                    .font(.caption)
                                    .foregroundStyle(Theme.negativeAmount)
                                    .privateAmount()
                            }
                        }
                    }
                    .padding()
                    .background(hasData ? Theme.cardBackground : Theme.subtleBackground)
                    .clipShape(.rect(cornerRadius: 10))
                }
            }
        }
    }
}

// MARK: - Previews

#Preview("Year Card") {
    YearCard(
        viewModel: NetWorthViewModel(modelContext: try! ModelContainer(
            for: FinancialItem.self, TrackedYear.self, UserSettings.self,
            Goal.self, RecurringItem.self, Milestone.self, CustomCategory.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        ).mainContext),
        year: 2025,
        data: YearlyData(
            year: 2025,
            assets: 250_000,
            liabilities: 100_000,
            netWorth: 150_000,
            assetCategoryTotal: ["Cash": 50_000, "Investments": 200_000],
            liabilityCategoryTotal: ["Mortgage": 100_000]
        )
    )
    .background(Color.black.ignoresSafeArea())
}
