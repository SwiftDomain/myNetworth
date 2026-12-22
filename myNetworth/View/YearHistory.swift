//
//  YearHistory.swift
//  myNetworth
//

import SwiftUI

/// Every year as a card. Tapping one shows it; pressing and holding offers to delete it.
struct YearHistory: View {
    var viewModel: NetWorthViewModel
    let selectedYear: Int
    let onSelect: (Int) -> Void
    let onDelete: (Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("History")
                .font(.title2)
                .bold()
                .foregroundStyle(Theme.textPrimary)
                .accessibilityAddTraits(.isHeader)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                ForEach(viewModel.years, id: \.self) { year in
                    Button {
                        onSelect(year)
                    } label: {
                        YearCard(
                            viewModel: viewModel,
                            year: year,
                            data: viewModel.getYearData(for: year),
                            isSelected: year == selectedYear
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(year == selectedYear ? .isSelected : [])
                    .contextMenu {
                        Button("Delete Year", systemImage: "trash", role: .destructive) {
                            onDelete(year)
                        }
                    }
                }
            }
        }
        .padding(.top, 8)
    }
}
