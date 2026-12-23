//
//  HomeTab.swift
//  myNetworth
//

import SwiftUI

// MARK: - Home Tab

/// Where Home can take the user.
private enum HomeDestination: Hashable {
    case debtPlanner
    case ask
}

/// The sheets Home can open.
private enum HomeSheet: Identifiable {
    case addYear
    case updateBalances(year: Int)
    case addGoal
    case quickStart
    case whatIf(NetWorthTimeline, NetWorthProjection)

    var id: String {
        switch self {
        case .quickStart: "quickStart"
        case .whatIf: "whatIf"
        case .addYear: "addYear"
        case .updateBalances(let year): "updateBalances-\(year)"
        case .addGoal: "addGoal"
        }
    }
}

struct HomeTab: View {
    var viewModel: NetWorthViewModel
    /// Opens the Year tab on a section of a year.
    let onOpenYear: (Int, YearSection) -> Void
    @AppStorage(DebtPayoffView.strategyKey) private var strategy = PayoffStrategy.snowball
    @State private var path = NavigationPath()
    @State private var sheet: HomeSheet?
    @State private var newYear = Calendar.current.component(.year, from: .now)
    /// The year chosen on the chart, or nil for the current one.
    @State private var selectedYear: Int?

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                Background(bgColor1: Theme.mainGradient1, bgColor2: Theme.mainGradient2)

                ScrollView {
                    VStack(spacing: 20) {
                        let timeline = viewModel.netWorthTimeline
                        let year = timeline.map(shownYear)

                        if let timeline, let year {
                            NetWorthChartCard(
                                timeline: timeline,
                                selectedYear: year,
                                currencyCode: viewModel.currencyCode,
                                lastUpdated: viewModel.netWorthSummary?.lastUpdated
                            ) { newYear in
                                // Back on the current year, follow it when a new one starts.
                                selectedYear = newYear == timeline.currentYear ? nil : newYear
                            }

                            // Needs two years of data, for a path to compare with.
                            if let projection = viewModel.netWorthProjection {
                                WhatIfCard {
                                    sheet = .whatIf(timeline, projection)
                                }
                            }

                            if timeline.entry(for: year)?.kind != .estimated {
                                YearDetailsButton(year: year) {
                                    onOpenYear(year, .summary)
                                }
                            }
                        }

                        if let step = viewModel.nextStep(strategy: strategy) {
                            NextStepCard(step: step) {
                                perform(step)
                            }
                        } else {
                            AllCaughtUpCard()
                        }

                        // Follows the year chosen on the chart, so it sits above the goal, which doesn't.
                        if let year {
                            WhatChangedCard(viewModel: viewModel, year: year)
                        }

                        if viewModel.goals.contains(where: { !$0.isAchieved }) {
                            GoalPreviewCard(viewModel: viewModel)
                        }

                        XyroxAdCard()
                    }
                    .padding()
                    .lightLargeTitle()
                }
            }
            .navigationTitle("myNetworth")
            // The backgrounds are dark in every appearance, so keep the bar text light.
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    NavigationLink(value: HomeDestination.ask) {
                        Label("Ask", systemImage: "bubble.left.and.text.bubble.right")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    HideAmountsButton()
                }
            }
            .navigationDestination(for: HomeDestination.self) { destination in
                switch destination {
                case .debtPlanner:
                    DebtPayoffView(viewModel: viewModel)
                case .ask:
                    AskView(viewModel: viewModel)
                }
            }
            .sheet(item: $sheet) { sheet in
                switch sheet {
                case .addYear:
                    AddYearView(viewModel: viewModel, newYear: $newYear) { addedYear in
                        onOpenYear(addedYear, .summary)
                    }
                case .updateBalances(let year):
                    UpdateBalancesView(viewModel: viewModel, year: year)
                case .addGoal:
                    GoalEditor(viewModel: viewModel)
                case .quickStart:
                    QuickStartView(viewModel: viewModel)
                case .whatIf(let timeline, let projection):
                    WhatIfView(viewModel: viewModel, timeline: timeline, projection: projection)
                }
            }
            // The monthly reminder was tapped: open the check-in, or whatever comes first.
            .onChange(of: AppRouter.shared.hasPendingCheckIn, initial: true) { _, isPending in
                guard isPending else { return }
                AppRouter.shared.hasPendingCheckIn = false
                path = NavigationPath()
                perform(viewModel.checkInStep())
            }
        }
    }

    /// The chosen year, or the current one if it's been deleted since.
    private func shownYear(in timeline: NetWorthTimeline) -> Int {
        selectedYear.flatMap { timeline.entry(for: $0)?.year } ?? timeline.currentYear
    }

    private func perform(_ step: NextStep) {
        switch step {
        case .addFirstYear:
            sheet = .quickStart
        case .startYear(let year, _):
            newYear = year
            sheet = .addYear
        case .addAccounts(let year):
            onOpenYear(year, .assets)
        case .updateBalances(let year, _):
            sheet = .updateBalances(year: year)
        case .setFirstGoal:
            sheet = .addGoal
        case .payOffNext:
            path.append(HomeDestination.debtPlanner)
        }
    }
}

// MARK: - Year Details Button

/// Opens the Year tab on the year Home shows.
private struct YearDetailsButton: View {
    let year: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Label("\(String(year)) details", systemImage: "chart.pie.fill")
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(Theme.textSecondary)
                    .accessibilityHidden(true)
            }
            .font(.headline)
            .foregroundStyle(Theme.textPrimary)
            .padding()
            .background(Theme.cardBackground)
            .clipShape(.rect(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Next Step Card

/// The one suggested action, which does it when tapped.
struct NextStepCard: View {
    let step: NextStep
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(.blue)
                    .frame(width: 36)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Next step")
                        .font(.caption)
                        .textCase(.uppercase)
                        .foregroundStyle(Theme.textSecondary)

                    Text(title)
                        .font(.headline)
                        .foregroundStyle(Theme.textPrimary)

                    detail
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(Theme.textSecondary)
            }
            .padding()
            .background(Theme.cardBackground)
            .clipShape(.rect(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }

    private var icon: String {
        switch step {
        case .addFirstYear, .startYear: "calendar.badge.plus"
        case .addAccounts: "plus.circle"
        case .updateBalances: "arrow.triangle.2.circlepath"
        case .setFirstGoal: "target"
        case .payOffNext: "chart.line.downtrend.xyaxis"
        }
    }

    private var title: String {
        switch step {
        case .addFirstYear: "Set up in a minute"
        case .startYear(let year, _): "Start \(String(year))"
        case .addAccounts(let year): "Add your \(String(year)) accounts"
        case .updateBalances(let year, _): "Update \(String(year)) balances"
        case .setFirstGoal: "Set your first goal"
        case .payOffNext(let debtName): "Pay off \(debtName) next"
        }
    }

    private var detail: Text {
        switch step {
        case .addFirstYear:
            Text("\(DeviceWording.current.tap) the accounts you have and add rough amounts.")
        case .startYear(_, let sourceYear?):
            Text("Begin with \(String(sourceYear))'s balances and update what changed.")
        case .startYear(_, nil):
            Text("Add this year to keep tracking your net worth.")
        case .addAccounts:
            Text("Enter what you own and owe this year.")
        case .updateBalances(_, let lastUpdated):
            Text("Last checked \(lastUpdated, format: .relative(presentation: .named)).")
        case .setFirstGoal:
            Text("Pick a number to aim for and watch your progress.")
        case .payOffNext:
            Text("Your payoff plan puts extra payments here first.")
        }
    }
}

// MARK: - All Caught Up Card

private struct AllCaughtUpCard: View {
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "checkmark.seal.fill")
                .font(.title2)
                .foregroundStyle(.green)
                .frame(width: 36)

            VStack(alignment: .leading, spacing: 2) {
                Text("You're all caught up")
                    .font(.headline)
                    .foregroundStyle(Theme.textPrimary)

                Text("Your balances are current. Check back next month.")
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            }

            Spacer()
        }
        .padding()
        .background(Theme.cardBackground)
        .clipShape(.rect(cornerRadius: 16))
    }
}
