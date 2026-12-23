//
//  LiabilitiesView.swift
//  myNetworth
//
//  Created by BeastMode on 12/5/25.
//

import SwiftUI
import SwiftData

/// A year's debts, for a screen that scrolls.
struct LiabilitiesContent: View {

    var viewModel: NetWorthViewModel
    let year: Int

    private var yearLiabilities: [FinancialItem] {
        viewModel.filteredItems(viewModel.liabilities.filter { $0.year == year })
    }

    var body: some View {
        VStack(spacing: 16) {
            if yearLiabilities.isEmpty {
                EmptyStateView(
                    icon: "creditcard",
                    message: "No liabilities yet",
                    subMessage: "Add your debts for \(year)"
                )
                .padding(.top, 100)
            } else {
                ForEach(yearLiabilities) { liability in
                    FinancialItemCard(
                        viewModel: viewModel,
                        item: liability,
                        type: .liability,
                        onDelete: { viewModel.deleteLiability(liability) }
                    )
                }

                CategoryChartView(
                    data: viewModel.getCategoryData(for: .liability, year: year),
                    title: "Liabilities by Category",
                    currencyCode: viewModel.currencyCode,
                    color: { viewModel.color(forCategory: $0, type: .liability) }
                )
            }
        }
    }
}

#Preview {
    LiabilitiesContent(
        viewModel: NetWorthViewModel(modelContext: try! ModelContainer(
            for: FinancialItem.self, TrackedYear.self, UserSettings.self,
            Goal.self, RecurringItem.self, Milestone.self, CustomCategory.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        ).mainContext),
        year: 2025
    )
    .padding()
    .background(Color.black)
}
