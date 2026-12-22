//
//  GoalEditingTests.swift
//  myNetworthTests
//
//  Changing a goal, and what that does to its progress and whether it's reached.
//

import Foundation
import Testing
@testable import myNetworth

@MainActor
@Suite("Goal editing")
struct GoalEditingTests {

    private let nextYear = Date.now.addingTimeInterval(365 * 24 * 60 * 60)

    /// A net worth of 60,000: 80,000 in savings and 20,000 on a card.
    private func store() throws -> TestStore {
        let store = try TestStore()
        store.viewModel.addYear(thisYear)
        store.addItem("Savings", 80_000, year: thisYear, category: "Cash", asset: true)
        store.addItem("Visa", 20_000, year: thisYear, category: "Credit Card", asset: false)
        return store
    }

    private func addGoal(_ target: Int, to store: TestStore) -> Goal {
        let goal = Goal(title: "Goal", targetAmount: target, targetDate: nextYear)
        store.viewModel.addGoal(goal)
        return goal
    }

    @Test("Saves every field")
    func savesEveryField() throws {
        let store = try store()
        let goal = addGoal(100_000, to: store)
        let date = nextYear.addingTimeInterval(86_400)
        store.viewModel.updateGoal(goal, title: "House", targetAmount: 160_000, targetDate: date, goalType: "asset")

        #expect(goal.title == "House")
        #expect(goal.targetAmount == 160_000)
        #expect(goal.targetDate == date)
        #expect(goal.hasTargetDate)
        #expect(goal.goalType == "asset")
        #expect(store.viewModel.goalProgress(for: goal) == 0.5)
    }

    @Test("A goal without a date sorts after dated ones")
    func removesTheDate() throws {
        let store = try store()
        let goal = addGoal(100_000, to: store)
        store.viewModel.updateGoal(goal, title: "Goal", targetAmount: 100_000, targetDate: nil, goalType: "netWorth")

        #expect(!goal.hasTargetDate)
        #expect(goal.targetDate == .distantFuture)
    }

    @Test("Raising a reached goal's target makes it active, to celebrate later")
    func raisingAReachedGoal() throws {
        let store = try store()
        let goal = addGoal(50_000, to: store)
        #expect(goal.isAchieved)
        store.viewModel.updateGoal(goal, title: "Goal", targetAmount: 90_000, targetDate: nextYear, goalType: "netWorth")

        #expect(!goal.isAchieved)
        #expect(goal.achievedDate == nil)
        #expect(!goal.isCelebrated)
        store.addItem("Bonus", 40_000, year: thisYear, category: "Cash", asset: true)
        #expect(store.viewModel.goalToCelebrate === goal)
    }

    @Test("Lowering a target below today marks it reached without a celebration")
    func loweringBelowToday() throws {
        let store = try store()
        let goal = addGoal(100_000, to: store)
        store.viewModel.updateGoal(goal, title: "Goal", targetAmount: 50_000, targetDate: nextYear, goalType: "netWorth")

        #expect(goal.isAchieved)
        #expect(goal.achievedDate != nil)
        #expect(store.viewModel.goalToCelebrate == nil)
    }

    @Test("Renaming a reached goal keeps it reached, even if the numbers dropped since")
    func renamingAReachedGoal() throws {
        let store = try store()
        let goal = addGoal(50_000, to: store)
        let achievedDate = goal.achievedDate
        store.addItem("Loan", 40_000, year: thisYear, category: "Auto Loan", asset: false)
        store.viewModel.updateGoal(goal, title: "First 50K", targetAmount: 50_000, targetDate: nextYear, goalType: "netWorth")

        #expect(goal.title == "First 50K")
        #expect(goal.isAchieved)
        #expect(goal.achievedDate == achievedDate)
    }

    @Test("Switching to a debt goal counts down from today's debt")
    func switchingToADebtGoal() throws {
        let store = try store()
        let goal = addGoal(100_000, to: store)
        store.viewModel.updateGoal(goal, title: "Goal", targetAmount: 0, targetDate: nextYear, goalType: "liability")

        #expect(goal.startAmount == 20_000)
        #expect(store.viewModel.goalProgress(for: goal) == 0)
    }

    @Test("Changing a debt goal's target keeps where it started")
    func changingADebtTarget() throws {
        let store = try store()
        let goal = Goal(title: "Debt-free", targetAmount: 0, targetDate: nextYear, goalType: "liability")
        store.viewModel.addGoal(goal)
        store.viewModel.liabilities.first?.amount = 15_000
        store.viewModel.updateGoal(goal, title: "Debt-free", targetAmount: 10_000, targetDate: nextYear, goalType: "liability")

        #expect(goal.startAmount == 20_000)
        #expect(store.viewModel.goalProgress(for: goal) == 0.5)
    }

    @Test("Percentages aren't one too low, and 100% means reached", arguments: [
        (145_000, 250_000, 58), (29, 100, 29), (249_999, 250_000, 99), (1, 1, 100), (0, 100, 0),
    ])
    func percent(amount: Int, target: Int, expected: Int) {
        #expect(GoalCoach.percent(Double(amount) / Double(target)) == expected)
    }
}
