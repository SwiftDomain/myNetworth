//
//  CategoryEditingTests.swift
//  myNetworthTests
//
//  Changing custom categories, and showing them in a year's breakdown.
//

import SwiftUI
import Testing
@testable import myNetworth

@MainActor
@Suite("Category editing")
struct CategoryEditingTests {

    private func addCategory(_ name: String, _ type: ItemType, to store: TestStore) -> CustomCategory {
        let category = CustomCategory(name: name, itemType: type.rawValue, colorHex: "#112233")
        store.viewModel.addCustomCategory(category)
        return category
    }

    @Test("A new name updates its items in every year, and nothing else")
    func renamingUpdatesItems() throws {
        let store = try TestStore()
        let medical = addCategory("Medical", .liability, to: store)
        _ = addCategory("Medical", .asset, to: store)
        let old = store.addItem("Hospital", 900, year: thisYear - 1, category: "Medical", asset: false)
        let new = store.addItem("Hospital", 500, year: thisYear, category: "Medical", asset: false)
        let asset = store.addItem("HSA", 700, year: thisYear, category: "Medical", asset: true)
        let other = store.addItem("Visa", 100, year: thisYear, category: "Credit Card", asset: false)
        let checked = new.updatedAt
        store.viewModel.updateCustomCategory(medical, name: " Health ", itemType: .liability, colorHex: "#445566")

        #expect(medical.name == "Health")
        #expect(medical.colorHex == "#445566")
        #expect([old.category, new.category] == ["Health", "Health"])
        #expect(asset.category == "Medical")
        #expect(other.category == "Credit Card")
        #expect(new.updatedAt == checked, "Renaming isn't checking the balance")
    }

    @Test("A debt keeps its rate and minimum payment")
    func renamingKeepsDebtTerms() throws {
        let store = try TestStore()
        let medical = addCategory("Medical", .liability, to: store)
        let debt = store.addItem("Hospital", 500, year: thisYear, category: "Medical", asset: false)
        store.viewModel.updateTerms(for: debt, annualRate: 7.5, minimumPayment: 40, isIncluded: true)
        store.viewModel.updateCustomCategory(medical, name: "Health", itemType: .liability, colorHex: "#112233")

        #expect(debt.category == "Health")
        #expect(store.viewModel.terms(for: debt)?.annualRate == 7.5)
        #expect(store.viewModel.terms(for: debt)?.minimumPayment == 40)
    }

    @Test("The type only changes while no items use the category")
    func typeIsLockedWhileInUse() throws {
        let store = try TestStore()
        let boat = addCategory("Boat", .asset, to: store)
        store.viewModel.updateCustomCategory(boat, name: "Boat", itemType: .liability, colorHex: "#112233")
        #expect(boat.itemType == "liability")

        store.addItem("Boat loan", 900, year: thisYear, category: "Boat", asset: false)
        #expect(store.viewModel.items(in: boat).count == 1)
        store.viewModel.updateCustomCategory(boat, name: "Boat", itemType: .asset, colorHex: "#112233")
        #expect(boat.itemType == "liability")
    }

    @Test("A category that shares a built-in's name leaves the built-in's items alone")
    func sharedNameLeavesBuiltInItems() throws {
        let store = try TestStore()
        let cash = addCategory("Cash", .asset, to: store)
        let savings = store.addItem("Savings", 900, year: thisYear, category: "Cash", asset: true)
        store.viewModel.updateCustomCategory(cash, name: "Coins", itemType: .asset, colorHex: "#112233")

        #expect(cash.name == "Coins")
        #expect(savings.category == "Cash")
    }

    @Test("Finds a name that's taken, whatever its case")
    func findsTakenNames() throws {
        let store = try TestStore()
        let boat = addCategory("Boat", .asset, to: store)
        let viewModel = store.viewModel

        #expect(viewModel.existingCategoryName(matching: " boat ", type: .asset) == "Boat")
        #expect(viewModel.existingCategoryName(matching: "credit card", type: .liability) == "Credit Card")
        #expect(viewModel.existingCategoryName(matching: "credit card", type: .asset) == nil)
        #expect(viewModel.existingCategoryName(matching: "BOAT", type: .asset, excluding: boat) == nil)
    }

    @Test("A year's breakdown includes custom categories, and adds up to its totals")
    func breakdownIncludesCustomCategories() throws {
        let store = try TestStore()
        store.viewModel.addYear(thisYear)
        store.addItem("Savings", 900, year: thisYear, category: "Cash", asset: true)
        store.addItem("Boat", 400, year: thisYear, category: "Boat", asset: true)
        store.addItem("Hospital", 300, year: thisYear, category: "Medical", asset: false)
        let data = store.viewModel.getYearData(for: thisYear)

        #expect(data.assetCategoryTotal == ["Cash": 900, "Boat": 400])
        #expect(data.liabilityCategoryTotal == ["Medical": 300])
    }

    @Test("Custom categories show in their own color")
    func usesTheCategorysColor() throws {
        let store = try TestStore()
        _ = addCategory("Boat", .asset, to: store)

        #expect(store.viewModel.color(forCategory: "Boat", type: .asset).toHex() == "#112233")
        #expect(store.viewModel.color(forCategory: "Boat", type: .liability) == .gray)
        #expect(store.viewModel.color(forCategory: "Cash", type: .asset) == .green)
    }

    @Test("A color stays the same when it's saved again, grays included", arguments: ["#0060FD", "#000000", "#FFFFFF", "#7B7B7B"])
    func colorRoundTrip(hex: String) throws {
        #expect(try #require(Color(hex: hex)).toHex() == hex)
        #expect(Color(UIColor(white: 0, alpha: 1)).toHex() == "#000000")
    }
}
