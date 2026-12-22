//
//  SavingTests.swift
//  myNetworthTests
//
//  Every change is saved right away, so force-quitting the app doesn't lose it.
//

import Foundation
import SwiftData
import Testing
@testable import myNetworth

@MainActor
@Suite("Saving")
struct SavingTests {

    /// What's in the store itself, leaving out changes that haven't been saved.
    private func saved<Model: PersistentModel>(_ type: Model.Type, in store: TestStore) throws -> [Model] {
        try ModelContext(store.container).fetch(FetchDescriptor<Model>())
    }

    @Test("Adding, changing and deleting an item")
    func items() throws {
        let store = try TestStore()
        let item = store.addItem("Savings", 900, year: thisYear, category: "Cash", asset: true)
        #expect(try saved(FinancialItem.self, in: store).map(\.amount) == [900])

        store.viewModel.updateAmounts([item.id: 950], of: [item])
        #expect(try saved(FinancialItem.self, in: store).map(\.amount) == [950])

        store.viewModel.deleteItem(item)
        #expect(try saved(FinancialItem.self, in: store).isEmpty)
    }

    @Test("Editing a goal")
    func goals() throws {
        let store = try TestStore()
        let goal = Goal(title: "Goal", targetAmount: 250_000, targetDate: .distantFuture)
        store.viewModel.addGoal(goal)
        store.viewModel.updateGoal(goal, title: "Goal", targetAmount: 100_000, targetDate: nil, goalType: "netWorth")
        #expect(try saved(Goal.self, in: store).map(\.targetAmount) == [100_000])
    }

    @Test("A celebration that's been seen isn't shown again")
    func celebration() throws {
        let store = try TestStore()
        store.viewModel.addYear(thisYear)
        let goal = Goal(title: "Goal", targetAmount: 500, targetDate: .distantFuture)
        store.viewModel.addGoal(goal)
        store.addItem("Savings", 900, year: thisYear, category: "Cash", asset: true)
        store.viewModel.markCelebrated(goal)
        #expect(try saved(Goal.self, in: store).map(\.isCelebrated) == [true])
    }

    @Test("Settings")
    func settings() throws {
        let store = try TestStore()
        store.viewModel.settings.requireBiometricLock = true
        store.viewModel.settings.currencyCode = "EUR"
        store.viewModel.saveSettings()
        let settings = try #require(try saved(UserSettings.self, in: store).first)
        #expect(settings.requireBiometricLock)
        #expect(settings.currencyCode == "EUR")
    }

    @Test("What's filled in when the app opens")
    func launch() throws {
        let store = try TestStore()
        let goal = Goal(title: "Debt-free", targetAmount: 0, targetDate: .distantFuture, goalType: "liability")
        store.context.insert(goal)
        store.context.insert(TrackedYear(year: thisYear))
        store.context.insert(FinancialItem(name: "Visa", amount: 700, year: thisYear, category: "Credit Card", itemType: "liability"))
        _ = NetWorthViewModel(modelContext: store.context)
        #expect(try saved(Goal.self, in: store).map(\.startAmount) == [700])
    }

    @Test("Data moved from an old version, before it's marked as moved")
    func migration() throws {
        let store = try TestStore()
        let suite = "SavingTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("[2019]", forKey: "years")
        MigrationManager.migrateIfNeeded(modelContext: store.context, defaults: defaults)

        #expect(defaults.bool(forKey: "swiftdata_migration_complete"))
        #expect(try saved(TrackedYear.self, in: store).map(\.year) == [2019])
    }
}
