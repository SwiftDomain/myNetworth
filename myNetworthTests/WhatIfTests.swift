//
//  WhatIfTests.swift
//  myNetworthTests
//
//  "What if you saved more?": extra monthly savings, their growth, and how much sooner they
//  reach a goal.
//

import Foundation
import Testing
@testable import myNetworth

@MainActor
@Suite("What if")
struct WhatIfTests {

    private func store(savings: [Int: Int]) throws -> TestStore {
        let store = try TestStore()
        for (year, amount) in savings {
            store.viewModel.addYear(year)
            store.addItem("Savings", amount, year: year, category: "Cash", asset: true)
        }
        return store
    }

    // MARK: Savings

    @Test("Extra savings compound every month")
    func compoundsMonthly() {
        let plan = SavingsPlan(extraPerMonth: 300, annualReturn: 11)

        #expect(plan.total(afterMonths: 60) == 23_855)
        #expect(plan.contributed(afterMonths: 60) == 18_000)
        #expect(plan.growth(afterMonths: 60) == 5_855)
    }

    @Test("Without a return, the total is what was put in")
    func noReturn() {
        let plan = SavingsPlan(extraPerMonth: 300, annualReturn: 0)

        #expect(plan.total(afterMonths: 60) == 18_000)
        #expect(plan.growth(afterMonths: 60) == 0)
    }

    @Test("Saving nothing extra adds nothing")
    func nothingSaved() {
        #expect(SavingsPlan(extraPerMonth: 0, annualReturn: 11).total(afterMonths: 240) == 0)
    }

    @Test("The largest amount and rate that can be typed still add up")
    func largestInputs() {
        let plan = SavingsPlan(extraPerMonth: 999_999_999_999, annualReturn: 30)

        #expect(plan.total(afterMonths: 240) > plan.contributed(afterMonths: 240))
    }

    // MARK: Typing

    @Test("Reads the digits of a typed amount", arguments: [
        ("300", 300), ("7,500", 7_500), ("1.250.000", 1_250_000), ("$75 000", 75_000), ("", 0), ("abc", 0),
        ("1234567890123456", 123_456_789_012),
    ])
    func readsAmount(text: String, expected: Int) {
        #expect(SavingsPlan.amount(from: text) == expected)
    }

    @Test("Adding to an amount stops at the largest one that can be typed", arguments: [
        (300, 500, 800), (999_999_999_999, 100, 999_999_999_999), (999_999_999_950, 100, 999_999_999_999),
    ])
    func addsToAmount(start: Int, added: Int, expected: Int) {
        var plan = SavingsPlan(extraPerMonth: start, annualReturn: 11)
        plan.add(added)

        #expect(plan.extraPerMonth == expected)
    }

    @Test("Reads a rate from 0 to 30 percent", arguments: [
        ("11", 11.0), ("7.5", 7.5), (" 0 ", 0.0), ("30", 30.0),
    ])
    func readsRate(text: String, expected: Double) {
        #expect(SavingsPlan.rate(from: text, locale: Locale(identifier: "en_US")) == expected)
    }

    @Test("Reads a rate typed with a decimal comma")
    func readsLocalizedRate() {
        #expect(SavingsPlan.rate(from: "7,5", locale: Locale(identifier: "de_DE")) == 7.5)
    }

    @Test("Turns down anything that isn't a rate from 0 to 30", arguments: ["", "abc", "-1", "31", "1100"])
    func rejectsRate(text: String) {
        #expect(SavingsPlan.rate(from: text, locale: Locale(identifier: "en_US")) == nil)
    }

    // MARK: Goals

    @Test("Extra savings reach a goal sooner")
    func goalSooner() {
        let forecast = GoalForecast(current: 145_000, target: 250_000, averageChangePerMonth: 1_369)

        #expect(forecast.monthsToReach() == 77)
        #expect(forecast.monthsToReach(with: SavingsPlan(extraPerMonth: 300, annualReturn: 11)) == 60)
    }

    @Test("A goal the current path never reaches can still be reached by saving")
    func goalOnlyWithSavings() {
        let forecast = GoalForecast(current: 10_000, target: 20_000, averageChangePerMonth: 0)

        #expect(forecast.monthsToReach() == nil)
        #expect(forecast.monthsToReach(with: SavingsPlan(extraPerMonth: 1_000, annualReturn: 0)) == 10)
    }

    @Test("Forecasts the goal Home features, from every year so far")
    func forecastsFeaturedGoal() throws {
        let store = try store(savings: [thisYear - 2: 10_000, thisYear: 34_000])
        store.viewModel.addGoal(Goal(title: "Fund", targetAmount: 50_000, targetDate: .distantFuture))

        #expect(store.viewModel.featuredGoalForecast == GoalForecast(current: 34_000, target: 50_000, averageChangePerMonth: 1_000))
    }

    @Test("An assets goal is forecast from assets, not net worth")
    func forecastsAssetGoal() throws {
        let store = try store(savings: [thisYear - 1: 10_000, thisYear: 22_000])
        store.addItem("Visa", 5_000, year: thisYear, category: "Credit Card", asset: false)
        store.viewModel.addGoal(Goal(title: "Fund", targetAmount: 50_000, targetDate: .distantFuture, goalType: "asset"))

        #expect(store.viewModel.featuredGoalForecast == GoalForecast(current: 22_000, target: 50_000, averageChangePerMonth: 1_000))
    }

    @Test("Saving more doesn't pay down debt, so debt goals have no forecast")
    func noForecastForDebtGoal() throws {
        let store = try store(savings: [thisYear - 1: 10_000, thisYear: 22_000])
        store.addItem("Visa", 5_000, year: thisYear, category: "Credit Card", asset: false)
        store.viewModel.addGoal(Goal(title: "Debt-free", targetAmount: 0, targetDate: .distantFuture, goalType: "liability"))

        #expect(store.viewModel.featuredGoalForecast == nil)
    }

    @Test("One year isn't enough for a forecast")
    func noForecastFromOneYear() throws {
        let store = try store(savings: [thisYear: 22_000])
        store.viewModel.addGoal(Goal(title: "Fund", targetAmount: 50_000, targetDate: .distantFuture))

        #expect(store.viewModel.featuredGoalForecast == nil)
    }
}
