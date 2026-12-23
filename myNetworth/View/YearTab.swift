//
//  YearTab.swift
//  myNetworth
//

import SwiftUI

// MARK: - Year Tab

/// The sheets the Year tab can open.
private enum YearSheet: Identifiable {
    case addYear
    case addItem(ItemType, year: Int)
    case updateBalances(year: Int)

    var id: String {
        switch self {
        case .addYear: "addYear"
        case .addItem(let type, let year): "addItem-\(type.rawValue)-\(year)"
        case .updateBalances(let year): "updateBalances-\(year)"
        }
    }
}

/// Everything about one year, starting with the current one. The drop-down at the top and History at
/// the bottom of the summary switch it to another.
struct YearTab: View {
    var viewModel: NetWorthViewModel
    @Binding var selection: YearSelection
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var scrollPosition = ScrollPosition(edge: .top)
    @State private var sheet: YearSheet?
    @State private var newYear = Calendar.current.component(.year, from: .now)
    @State private var yearPendingDeletion: Int?
    @State private var showingDeleteYearConfirmation = false

    var body: some View {
        NavigationStack {
            ZStack {
                Background(bgColor1: Theme.mainGradient1, bgColor2: Theme.mainGradient2)

                ScrollView {
                    VStack(spacing: 20) {
                        if let year = viewModel.shownYear(selected: selection.year) {
                            header(for: year)
                            sectionPicker
                            content(for: year)
                        } else {
                            noYears
                        }
                    }
                    .padding()
                    .lightLargeTitle()
                }
                .scrollPosition($scrollPosition)
                .onChange(of: selection.openCount) {
                    withAnimation(reduceMotion ? nil : .default) {
                        scrollPosition.scrollTo(edge: .top)
                    }
                }
            }
            .navigationTitle("Year")
            // The backgrounds are dark in every appearance, so keep the bar text light.
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    HideAmountsButton()
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add Year", systemImage: "calendar.badge.plus") {
                        sheet = .addYear
                    }
                }
            }
            .sheet(item: $sheet) { sheet in
                switch sheet {
                case .addYear:
                    AddYearView(viewModel: viewModel, newYear: $newYear) { addedYear in
                        open(addedYear)
                    }
                case .addItem(let type, let year):
                    AddItemView(viewModel: viewModel, type: type, year: year)
                case .updateBalances(let year):
                    UpdateBalancesView(viewModel: viewModel, year: year)
                }
            }
            .confirmationDialog(
                "Delete this year?",
                isPresented: $showingDeleteYearConfirmation,
                titleVisibility: .visible,
                presenting: yearPendingDeletion
            ) { year in
                Button("Delete \(String(year))", role: .destructive) {
                    viewModel.deleteYear(year)
                }
            } message: { year in
                Text("Every asset and liability recorded for \(String(year)) will be permanently deleted.")
            }
        }
    }

    // MARK: Header

    private func header(for year: Int) -> some View {
        HStack(spacing: 4) {
            YearMenu(years: viewModel.years, selectedYear: year, font: .title2, onSelect: select)

            Spacer(minLength: 0)

            Menu {
                Button("Add Asset", systemImage: "dollarsign.circle") {
                    sheet = .addItem(.asset, year: year)
                }
                Button("Add Debt", systemImage: "creditcard") {
                    sheet = .addItem(.liability, year: year)
                }
            } label: {
                Label("Add", systemImage: "plus.circle.fill")
                    .labelStyle(.iconOnly)
                    .font(.title)
                    .frame(minWidth: 44, minHeight: 44)
            }
        }
        // Any larger and the year and the button no longer fit on one line.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var sectionPicker: some View {
        Picker("Section", selection: $selection.section) {
            ForEach(YearSection.allCases) { section in
                Text(section.rawValue).tag(section)
            }
        }
        .pickerStyle(.segmented)
        // Dark in every appearance, like the screen behind it.
        .environment(\.colorScheme, .dark)
    }

    // MARK: Content

    @ViewBuilder
    private func content(for year: Int) -> some View {
        @Bindable var viewModel = viewModel

        switch selection.section {
        case .summary:
            summary(of: year)
        case .assets:
            AssetsContent(viewModel: viewModel, year: year)
                .searchable(text: $viewModel.searchText, prompt: "Search assets")
        case .liabilities:
            LiabilitiesContent(viewModel: viewModel, year: year)
                .searchable(text: $viewModel.searchText, prompt: "Search liabilities")
        case .monthly:
            MonthlyBreakdownContent(viewModel: viewModel, year: year)
        case .all:
            YearTotalsCard(data: viewModel.getYearData(for: year), currencyCode: viewModel.currencyCode)
            AllItemsContent(viewModel: viewModel, year: year)
                .searchable(text: $viewModel.searchText, prompt: "Search all items")
        }
    }

    @ViewBuilder
    private func summary(of year: Int) -> some View {
        if viewModel.latestEntries(in: year).isEmpty {
            EmptyStateView(
                icon: "tray",
                message: "No accounts in \(year) yet",
                subMessage: "\(DeviceWording.current.tap) + to add what you own and owe"
            )
            .padding(.vertical, 20)
        } else {
            if !viewModel.yearlyItems(in: year).isEmpty {
                UpdateBalancesCard {
                    sheet = .updateBalances(year: year)
                }
            }

            YearTotalsCard(data: viewModel.getYearData(for: year), currencyCode: viewModel.currencyCode)
            YearSummaryDetails(viewModel: viewModel, year: year)
        }

        YearHistory(viewModel: viewModel, selectedYear: year, onSelect: open) { year in
            yearPendingDeletion = year
            showingDeleteYearConfirmation = true
        }
    }

    @ViewBuilder
    private var noYears: some View {
        EmptyStateView(
            icon: "calendar",
            message: "No years added yet",
            subMessage: "Add a year to start tracking your net worth"
        )
        .padding(.top, 60)

        Button("Add Year", systemImage: "calendar.badge.plus") {
            sheet = .addYear
        }
        .buttonStyle(.borderedProminent)
    }

    // MARK: Actions

    private func select(_ year: Int) {
        selection.select(year, currentYear: viewModel.shownYear(selected: nil))
    }

    /// Goes to a year's summary, from the top.
    private func open(_ year: Int) {
        selection.open(year, .summary, currentYear: viewModel.shownYear(selected: nil))
    }
}
