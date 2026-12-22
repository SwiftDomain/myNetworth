//
//  UpdateBalancesCard.swift
//  myNetworth
//

import SwiftUI

/// Opens Update Balances from a year's summary.
struct UpdateBalancesCard: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.title2)
                    .foregroundStyle(.blue)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Update Balances")
                        .font(.headline)
                        .foregroundStyle(Theme.textPrimary)
                    Text("Go through each item and keep or change its amount")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }
                .multilineTextAlignment(.leading)

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(Theme.textSecondary)
                    .accessibilityHidden(true)
            }
            .padding()
            .background(Theme.cardBackground)
            .clipShape(.rect(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}
