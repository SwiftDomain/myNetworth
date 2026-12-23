//
//  MainTabView.swift
//  myNetworth
//

import SwiftUI
import Charts
import WidgetKit

// MARK: - Privacy

/// Shows or hides every amount in the app.
struct HideAmountsButton: View {
    @AppStorage(SharedStore.hideAmountsKey, store: SharedStore.defaults) private var hideAmounts = false

    var body: some View {
        Button(
            hideAmounts ? "Show Amounts" : "Hide Amounts",
            systemImage: hideAmounts ? "eye.slash.fill" : "eye.fill"
        ) {
            hideAmounts.toggle()
        }
    }
}

// MARK: - Large Titles

extension View {
    /// Keeps the large navigation title light on a screen drawn on the dark gradient.
    ///
    /// On iOS 26 the large title is often drawn inside the screen's scroll view instead of the
    /// navigation bar, out of reach of `toolbarColorScheme(.dark, for: .navigationBar)`, so it
    /// turned black in light mode. Apply this to the content of the screen's `ScrollView`: it gives
    /// that scroll view the dark style, and its content the app's own style back, so menus, sheets
    /// and pushed screens still follow the appearance setting.
    func lightLargeTitle() -> some View {
        background(LargeTitleStyler())
    }
}

/// Gives the UIKit scroll view it sits in the dark style, and the content inside it the app's style.
private struct LargeTitleStyler: UIViewRepresentable {
    func makeUIView(context: Context) -> StylerView {
        StylerView()
    }

    func updateUIView(_ uiView: StylerView, context: Context) {
        uiView.contentStyle = UIUserInterfaceStyle(context.environment.colorScheme)
    }

    final class StylerView: UIView {
        var contentStyle = UIUserInterfaceStyle.unspecified {
            didSet { applyStyles() }
        }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            applyStyles()
        }

        private func applyStyles() {
            // Walk up to the scroll view, keeping hold of its child that holds the content.
            var content: UIView = self
            while let parent = content.superview {
                if let scrollView = parent as? UIScrollView {
                    scrollView.overrideUserInterfaceStyle = .dark
                    content.overrideUserInterfaceStyle = contentStyle
                    return
                }
                content = parent
            }
        }
    }
}

// MARK: - Main Tab View

enum AppTab: Hashable {
    case home, year, plan, settings
}

struct MainTabView: View {
    var viewModel: NetWorthViewModel
    @AppStorage(SharedStore.hideAmountsKey, store: SharedStore.defaults) private var hideAmounts = false
    @AppStorage(QuickStartView.seenKey) private var hasSeenQuickStart = false
    @State private var selectedTab = AppTab.home
    @State private var yearSelection = YearSelection()
    @State private var showingQuickStart = false

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Home", systemImage: "house.fill", value: AppTab.home) {
                HomeTab(viewModel: viewModel, onOpenYear: openYear)
            }

            Tab("Year", systemImage: "list.bullet.rectangle.portrait.fill", value: AppTab.year) {
                YearTab(viewModel: viewModel, selection: $yearSelection)
            }

            Tab("Plan", systemImage: "target", value: AppTab.plan) {
                PlanTab(viewModel: viewModel)
            }

            Tab("Settings", systemImage: "gearshape.fill", value: AppTab.settings) {
                SettingsView(viewModel: viewModel)
            }
        }
        .macSidebar()
        .overlay {
            if let goal = viewModel.goalToCelebrate {
                GoalCelebrationView(goal: goal, currencyCode: viewModel.currencyCode) {
                    viewModel.markCelebrated(goal)
                }
            }
        }
        // Amounts marked `.privateAmount()` are masked while this is on.
        .redacted(reason: hideAmounts ? .privacy : [])
        .onChange(of: AppRouter.shared.checkInRequests) {
            // Home opens the check-in, except for a year without accounts, which is on the Year tab.
            if case .addAccounts(let year) = viewModel.checkInStep() {
                AppRouter.shared.hasPendingCheckIn = false
                openYear(year, .assets)
            } else {
                selectedTab = .home
            }
        }
        .onChange(of: hideAmounts) {
            // The widgets mask amounts too, so redraw them straight away.
            WidgetCenter.shared.reloadAllTimelines()
        }
        .onAppear {
            // New users start with setup rather than an empty app, once.
            if viewModel.years.isEmpty && !hasSeenQuickStart {
                showingQuickStart = true
            }
        }
        .onChange(of: viewModel.years.isEmpty) { _, isEmpty in
            // On a new device, the data from iCloud can arrive while setup is open.
            if !isEmpty {
                showingQuickStart = false
            }
        }
        .fullScreenCover(isPresented: $showingQuickStart) {
            QuickStartView(viewModel: viewModel)
        }
    }

    private func openYear(_ year: Int, _ section: YearSection) {
        // A search left on the Year tab would hide some of the year's accounts.
        viewModel.searchText = ""
        yearSelection.open(year, section, currentYear: viewModel.shownYear(selected: nil))
        selectedTab = .year
    }
}

private extension View {
    /// Shows the tabs in a sidebar on the Mac, and as they are elsewhere.
    @ViewBuilder
    func macSidebar() -> some View {
        if DeviceWording.current.isMac {
            tabViewStyle(.sidebarAdaptable)
        } else {
            self
        }
    }
}

// MARK: - Plan Tab

struct PlanTab: View {
    var viewModel: NetWorthViewModel

    private var currency: IntegerFormatStyle<Int>.Currency {
        .currency(code: viewModel.currencyCode).precision(.fractionLength(0))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Background(bgColor1: Theme.mainGradient1, bgColor2: Theme.mainGradient2)

                ScrollView {
                    VStack(spacing: 16) {
                        NavigationLink {
                            GoalsListView(viewModel: viewModel)
                        } label: {
                            PlanRow(icon: "target", color: .blue, title: "Goals", detail: goalsDetail)
                        }

                        NavigationLink {
                            DebtPayoffView(viewModel: viewModel)
                        } label: {
                            PlanRow(
                                icon: "chart.line.downtrend.xyaxis",
                                color: .orange,
                                title: "Debt Payoff Planner",
                                detail: debtDetail,
                                isDetailPrivate: true
                            )
                        }

                        NavigationLink {
                            OverallAnalysisView(viewModel: viewModel)
                        } label: {
                            PlanRow(
                                icon: "chart.bar.fill",
                                color: .green,
                                title: "Analysis",
                                detail: Text("Net worth over time, year by year")
                            )
                        }

                        NavigationLink {
                            AskView(viewModel: viewModel)
                        } label: {
                            PlanRow(
                                icon: "bubble.left.and.text.bubble.right",
                                color: .purple,
                                title: "Ask About Your Money",
                                detail: Text("Questions about your numbers, answered on your \(DeviceWording.current.device)")
                            )
                        }
                    }
                    .padding()
                    .lightLargeTitle()
                }
            }
            .navigationTitle("Plan")
            // The backgrounds are dark in every appearance, so keep the bar text light.
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HideAmountsButton()
                }
            }
        }
    }

    private var goalsDetail: Text {
        let activeGoals = viewModel.goals.filter { !$0.isAchieved }
        guard let goal = viewModel.featuredGoal else {
            return viewModel.goals.isEmpty
                ? Text("Set a goal and track your progress")
                : Text("Every goal reached")
        }
        let percent = Int((viewModel.goalProgress(for: goal) * 100).rounded())
        return Text("\(activeGoals.count) active · \(goal.title) \(percent)%")
    }

    private var debtDetail: Text {
        let debts = viewModel.plannerDebts
        guard !debts.isEmpty else {
            return viewModel.currentDebts.isEmpty
                ? Text("No debts to pay off")
                : Text("Choose which debts to include")
        }
        let total = debts.reduce(0) { $0 + $1.balance }
        return Text("\(debts.count) \(debts.count == 1 ? "debt" : "debts") · \(total, format: currency)")
    }
}

/// A large row linking to one of the planning screens.
private struct PlanRow: View {
    let icon: String
    let color: Color
    let title: String
    let detail: Text
    var isDetailPrivate = false

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
                .frame(width: 40, height: 40)
                .background(color.opacity(0.15))
                .clipShape(.rect(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Theme.textPrimary)

                if isDetailPrivate {
                    detail
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                        .privateAmount()
                } else {
                    detail
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundStyle(Theme.textSecondary)
        }
        .padding()
        .background(Theme.cardBackground)
        .clipShape(.rect(cornerRadius: 16))
    }
}
