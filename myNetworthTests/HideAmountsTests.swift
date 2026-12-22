//
//  HideAmountsTests.swift
//  myNetworthTests
//
//  What VoiceOver reads on screens with amounts, shown and hidden.
//

import SwiftUI
import Testing
import UIKit
@testable import myNetworth

@MainActor
@Suite("Hide Amounts and VoiceOver", .serialized)
struct HideAmountsTests {

    // MARK: Reading a view

    /// Everything VoiceOver would read in a view.
    private func spokenText(in view: some View, hidingAmounts: Bool) async throws -> String {
        let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.frame = CGRect(x: 0, y: 0, width: 402, height: 2_000)
        window.rootViewController = UIHostingController(
            rootView: view.redacted(reason: hidingAmounts ? .privacy : [])
        )
        window.isHidden = false
        window.layoutIfNeeded()
        try await Task.sleep(for: .milliseconds(200))
        defer { window.isHidden = true }

        var spoken: [String] = []
        collect(from: window, into: &spoken)
        return spoken.joined(separator: " | ")
    }

    private func collect(from element: NSObject, into spoken: inout [String]) {
        // VoiceOver prefers the attributed versions, which can differ.
        spoken += [
            element.accessibilityLabel,
            element.accessibilityAttributedLabel?.string,
            element.accessibilityValue,
            element.accessibilityAttributedValue?.string,
        ].compactMap(\.self)

        let children = (element.accessibilityElements ?? []).compactMap { $0 as? NSObject }
        if !children.isEmpty {
            children.forEach { collect(from: $0, into: &spoken) }
        } else if let view = element as? UIView {
            view.subviews.forEach { collect(from: $0, into: &spoken) }
        }
    }

    private func store() throws -> TestStore {
        let store = try TestStore()
        store.viewModel.addYear(thisYear - 1)
        store.viewModel.addYear(thisYear)
        store.addItem("Savings", 41_111, year: thisYear - 1, category: "Cash", asset: true)
        store.addItem("Savings", 52_222, year: thisYear, category: "Cash", asset: true)
        store.addItem("Visa", 3_333, year: thisYear, category: "Credit Card", asset: false)
        return store
    }

    /// The amounts in `store()`, and their totals and differences.
    private let amounts = ["41,111", "52,222", "3,333", "48,889", "11,111", "7,778"]

    private func expectHidden(_ view: some View, keeping label: String) async throws {
        let shown = try await spokenText(in: view, hidingAmounts: false)
        #expect(amounts.contains { shown.contains($0) }, "Reads amounts when they're shown: \(shown)")

        let hidden = try await spokenText(in: view, hidingAmounts: true)
        #expect(!amounts.contains { hidden.contains($0) }, "Read a hidden amount: \(hidden)")
        #expect(hidden.contains(label), "Still reads the rest: \(hidden)")
        #expect(hidden.contains("Amount hidden"), "Says that it's hidden: \(hidden)")
        #expect(!hidden.contains("\u{100BB7}"), "Read the mask's symbols: \(hidden)")
    }

    // MARK: Tests

    @Test("Asset and debt cards")
    func itemCard() async throws {
        let store = try store()
        let item = try #require(store.viewModel.assets.first { $0.year == thisYear })
        try await expectHidden(
            FinancialItemCard(viewModel: store.viewModel, item: item, type: .asset) {},
            keeping: "Savings"
        )
    }

    @Test("History")
    func history() async throws {
        let store = try store()
        try await expectHidden(
            YearHistory(viewModel: store.viewModel, selectedYear: thisYear, onSelect: { _ in }, onDelete: { _ in }),
            keeping: String(thisYear)
        )
    }

    @Test("Totals card")
    func totals() async throws {
        let store = try store()
        let card = YearTotalsCard(data: store.viewModel.getYearData(for: thisYear), currencyCode: "USD")

        let shown = try await spokenText(in: card, hidingAmounts: false)
        for total in ["Net Worth, $48,889", "Assets, $52,222", "Liabilities, $3,333"] {
            #expect(shown.contains("| \(total)") || shown.hasPrefix(total), "Reads each total with its name: \(shown)")
        }

        try await expectHidden(card, keeping: "Assets")
    }

    @Test("Summary, with its chart")
    func summary() async throws {
        let store = try store()
        try await expectHidden(
            YearSummaryDetails(viewModel: store.viewModel, year: thisYear),
            keeping: "Assets by Category"
        )
    }

    @Test("Debt payoff planner")
    func planner() async throws {
        let store = try store()
        try await expectHidden(
            NavigationStack { DebtPayoffView(viewModel: store.viewModel) },
            keeping: "Visa"
        )
    }

    @Test("Analysis, with its charts")
    func analysis() async throws {
        let store = try store()
        try await expectHidden(
            NavigationStack { OverallAnalysisView(viewModel: store.viewModel) },
            keeping: "Net Worth"
        )
    }
}
