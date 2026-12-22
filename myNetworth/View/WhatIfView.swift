//
//  WhatIfView.swift
//  myNetworth
//

import SwiftUI

/// "What if you saved more?": where extra monthly savings could take the user's net worth and
/// how much sooner they'd reach their goal. Nothing here changes any balances or goals.
struct WhatIfView: View {
    var viewModel: NetWorthViewModel
    let timeline: NetWorthTimeline
    let projection: NetWorthProjection

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The last yearly return typed, remembered on this device.
    @AppStorage("whatIf.annualReturn") private var savedReturn = SavingsPlan.defaultAnnualReturn
    @State private var plan: SavingsPlan
    @State private var years = NetWorthProjection.horizons[0]
    @FocusState private var focusedField: WhatIfInputCard.Field?

    init(viewModel: NetWorthViewModel, timeline: NetWorthTimeline, projection: NetWorthProjection) {
        self.viewModel = viewModel
        self.timeline = timeline
        self.projection = projection
        let savedReturn = UserDefaults.standard.object(forKey: "whatIf.annualReturn") as? Double
        _plan = State(initialValue: SavingsPlan(
            extraPerMonth: 300,
            annualReturn: savedReturn ?? SavingsPlan.defaultAnnualReturn
        ))
    }

    private var currency: IntegerFormatStyle<Int>.Currency {
        .currency(code: viewModel.currencyCode).precision(.fractionLength(0))
    }

    var body: some View {
        let months = years * 12
        let extra = plan.total(afterMonths: months)

        NavigationStack {
            ZStack {
                Background(bgColor1: Theme.mainGradient1, bgColor2: Theme.mainGradient2)

                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Your net worth in \(String(projection.baseYear + years))")
                                    .font(.subheadline)
                                    .foregroundStyle(Theme.textSecondary)

                                Text(projection.netWorth(inYears: years) + extra, format: currency)
                                    .font(.system(.largeTitle, design: .rounded, weight: .bold).scaled(by: 1.4))
                                    .foregroundStyle(Theme.textPrimary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.4)
                                    .privateAmount()

                                if extra > 0 {
                                    Text("\(extra, format: currency) more than your path now")
                                        .font(.subheadline)
                                        .foregroundStyle(Theme.positiveAmount)
                                        .privateAmount()
                                } else {
                                    Text("Your path now")
                                        .font(.subheadline)
                                        .foregroundStyle(Theme.textSecondary)
                                }
                            }
                            .accessibilityElement(children: .combine)

                            WhatIfChart(timeline: timeline, projection: projection, plan: plan, years: years)
                                .frame(height: 220)
                                // Larger year labels don't fit side by side.
                                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                                // The amounts above say the same thing.
                                .accessibilityHidden(true)

                            WhatIfLegend()

                            Picker("Years ahead", selection: $years) {
                                ForEach(NetWorthProjection.horizons, id: \.self) { horizon in
                                    Text("\(horizon) years").tag(horizon)
                                }
                            }
                            .pickerStyle(.segmented)
                            .environment(\.colorScheme, .dark)

                            WhatIfInputCard(plan: $plan, currencyCode: viewModel.currencyCode, focusedField: $focusedField) {
                                withAnimation(reduceMotion ? nil : .smooth) {
                                    proxy.scrollTo(WhatIfInputCard.rateErrorID, anchor: .bottom)
                                }
                            }

                            VStack(spacing: 8) {
                                LabeledContent("You put in") {
                                    Text(plan.contributed(afterMonths: months), format: currency)
                                        .foregroundStyle(Theme.textPrimary)
                                        .privateAmount()
                                }
                                LabeledContent("Growth on it") {
                                    Text("+\(plan.growth(afterMonths: months), format: currency)")
                                        .foregroundStyle(Theme.positiveAmount)
                                        .privateAmount()
                                }
                            }
                            .font(.subheadline)
                            .foregroundStyle(Theme.textSecondary)
                            .padding()
                            .background(Theme.cardBackground)
                            .clipShape(.rect(cornerRadius: 16))

                            if let goal = viewModel.featuredGoal, let forecast = viewModel.featuredGoalForecast {
                                WhatIfGoalCard(title: goal.title, forecast: forecast, plan: plan, currency: currency)
                            }

                            Text("An estimate, not a promise. Real returns go up and down.")
                                .font(.caption)
                                .foregroundStyle(Theme.textSecondary)
                        }
                        .padding()
                    }
                    .scrollDismissesKeyboard(.interactively)
                }
            }
            .navigationTitle("What if")
            .navigationBarTitleDisplayMode(.inline)
            // The backgrounds are dark in every appearance, so keep the bar text light.
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    // The number pad has no return key, so the first tap puts it away.
                    Button("Done", action: done)
                }
            }
        }
        .onChange(of: plan.annualReturn) { _, newReturn in
            savedReturn = newReturn
        }
    }

    private func done() {
        if focusedField != nil {
            focusedField = nil
        } else {
            dismiss()
        }
    }
}

/// Which line is which on the What if chart.
private struct WhatIfLegend: View {
    var body: some View {
        HStack(spacing: 16) {
            HStack(spacing: 6) {
                Capsule()
                    .fill(Theme.positiveAmount)
                    .frame(width: 20, height: 3)
                Text("With more saved")
            }
            HStack(spacing: 6) {
                HStack(spacing: 4) {
                    ForEach(0..<3, id: \.self) { _ in
                        Circle().frame(width: 4, height: 4)
                    }
                }
                .foregroundStyle(Theme.link)
                Text("Your path now")
            }
        }
        .font(.caption)
        .foregroundStyle(Theme.textSecondary)
        .accessibilityHidden(true)
    }
}
