//
//  YearTotalsCard.swift
//  myNetworth
//

import SwiftUI

/// A year's net worth, with the assets and liabilities behind it.
struct YearTotalsCard: View {
    let data: YearlyData
    let currencyCode: String
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // One above the other when the text is too large to sit side by side.
        let totalsLayout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))

        VStack(spacing: 20) {
            total(
                "Net Worth",
                data.netWorth,
                color: data.netWorth > 0 ? Theme.positiveAmount : Theme.negativeAmount,
                titleFont: .title,
                amountFont: .title
            )

            totalsLayout {
                total("Assets", data.assets, color: Theme.positiveAmount)
                total("Liabilities", data.liabilities, color: Theme.negativeAmount)
            }
        }
        .padding()
        .background(Theme.subtleBackground)
        .clipShape(.rect(cornerRadius: 16))
    }

    private func total(
        _ title: LocalizedStringKey,
        _ amount: Int,
        color: Color,
        titleFont: Font = .callout,
        amountFont: Font = .subheadline
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(titleFont)
                .foregroundStyle(Theme.textPrimary)

            Text(amount, format: .currency(code: currencyCode).precision(.fractionLength(0)))
                .font(amountFont)
                .bold()
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .privateAmount()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
