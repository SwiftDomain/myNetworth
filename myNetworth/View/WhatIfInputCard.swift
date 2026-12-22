//
//  WhatIfInputCard.swift
//  myNetworth
//

import SwiftUI

/// Where the extra monthly savings and their yearly return are typed.
struct WhatIfInputCard: View {
    enum Field {
        case amount, rate
    }

    @Binding var plan: SavingsPlan
    let currencyCode: String
    @FocusState.Binding var focusedField: Field?
    /// Called when the message about the rate appears, to scroll it out from behind the keyboard.
    let onRateError: () -> Void

    /// Identifies the message about the rate, for scrolling to it.
    static let rateErrorID = "rateError"

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .title3) private var rateWidth = 110.0
    @State private var amount: TypedAmount
    @State private var rateText: String
    /// The rate to go back to when what's typed isn't one, such as 45, which starts out as 4.
    @State private var rateBeforeTyping: Double

    private static let quickAmounts = [100, 500, 1_000, 5_000]

    init(plan: Binding<SavingsPlan>, currencyCode: String, focusedField: FocusState<Field?>.Binding, onRateError: @escaping () -> Void) {
        _plan = plan
        self.currencyCode = currencyCode
        _focusedField = focusedField
        self.onRateError = onRateError
        _amount = State(initialValue: TypedAmount(plan.wrappedValue.extraPerMonth, hidesZero: true))
        _rateText = State(initialValue: Self.text(for: plan.wrappedValue.annualReturn))
        _rateBeforeTyping = State(initialValue: plan.wrappedValue.annualReturn)
    }

    private var currency: IntegerFormatStyle<Int>.Currency {
        .currency(code: currencyCode).precision(.fractionLength(0))
    }

    private var isRateValid: Bool {
        SavingsPlan.rate(from: rateText) != nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Save more each month")
                .font(.headline)
                .foregroundStyle(Theme.textPrimary)

            HStack(spacing: 4) {
                Text(NetWorthViewModel.currencySymbol(for: currencyCode))
                    .accessibilityHidden(true)
                AmountField(
                    title: "Save more each month",
                    amount: $amount,
                    prompt: Text("0").foregroundStyle(Theme.placeholder)
                )
                    .focused($focusedField, equals: .amount)
                if plan.extraPerMonth > 0 {
                    Button("Clear Amount", systemImage: "xmark", action: clearAmount)
                        .labelStyle(.iconOnly)
                        .font(.body)
                        .foregroundStyle(Theme.textSecondary)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(.rect)
                }
            }
            .font(.title.bold().monospacedDigit())
            .padding(.leading, 14)
            .padding(.trailing, 4)
            .frame(minHeight: 56)
            .modifier(TypingBox())

            // One row, or two when large text doesn't fit in one.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    quickButtons(Self.quickAmounts)
                }
                VStack(spacing: 8) {
                    HStack(spacing: 8) { quickButtons(Array(Self.quickAmounts.prefix(2))) }
                    HStack(spacing: 8) { quickButtons(Array(Self.quickAmounts.suffix(2))) }
                }
            }

            Divider()
                .overlay(Theme.textPrimary.opacity(0.2))

            // Large text needs the box on a line of its own.
            let rateLayout = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
                : AnyLayout(HStackLayout())
            rateLayout {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Yearly return")
                        .font(.headline)
                        .foregroundStyle(Theme.textPrimary)
                    Text("Compounded monthly")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }

                if !dynamicTypeSize.isAccessibilitySize {
                    Spacer()
                }

                HStack(spacing: 4) {
                    TextField("Yearly return", text: $rateText, prompt: Text("0").foregroundStyle(Theme.placeholder))
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .focused($focusedField, equals: .rate)
                    Text("%")
                }
                .font(.title3.bold().monospacedDigit())
                .padding(.horizontal, 14)
                .frame(width: rateWidth)
                .frame(minHeight: 48)
                .modifier(TypingBox(hasError: !isRateValid))
            }

            if !isRateValid {
                Label("Enter a rate from 0 to 30", systemImage: "exclamationmark.triangle.fill")
                    .font(.headline)
                    .foregroundStyle(Theme.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(Theme.errorBackground, in: .rect(cornerRadius: 12))
                    .id(Self.rateErrorID)
            }
        }
        .foregroundStyle(Theme.textPrimary)
        .padding()
        .background(Theme.cardBackground)
        .clipShape(.rect(cornerRadius: 16))
        .onChange(of: amount.value) { _, newAmount in
            plan.extraPerMonth = newAmount ?? 0
        }
        .onChange(of: rateText) { _, newText in
            plan.annualReturn = SavingsPlan.rate(from: newText) ?? rateBeforeTyping
        }
        .onChange(of: isRateValid) { _, isValid in
            guard !isValid else { return }
            AccessibilityNotification.Announcement(String(localized: "Enter a rate from 0 to 30")).post()
            onRateError()
        }
        .onChange(of: focusedField) { oldField, newField in
            if newField == .rate {
                rateBeforeTyping = plan.annualReturn
            } else if oldField == .rate {
                // Shows the rate in use again if what was typed isn't one.
                rateText = Self.text(for: plan.annualReturn)
            }
        }
    }

    private func quickButtons(_ amounts: [Int]) -> some View {
        ForEach(amounts, id: \.self) { amount in
            Button {
                add(amount)
            } label: {
                Text("+\(amount, format: currency)")
                    .font(.subheadline)
                    .lineLimit(1)
                    .fixedSize()
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(Theme.cardBackground, in: .capsule)
            }
            .buttonStyle(.plain)
        }
    }

    private func add(_ amount: Int) {
        plan.add(amount)
        self.amount = TypedAmount(plan.extraPerMonth, hidesZero: true)
    }

    private func clearAmount() {
        amount.text = ""
    }

    private static func text(for rate: Double) -> String {
        rate.formatted(.number.precision(.fractionLength(0...2)))
    }
}

/// The dark outlined box around something typed, red when it needs fixing.
private struct TypingBox: ViewModifier {
    var hasError = false

    func body(content: Content) -> some View {
        content
            .background(Theme.mainGradient1, in: .rect(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12)
                .strokeBorder(hasError ? Theme.errorBorder : Theme.link, lineWidth: hasError ? 2 : 1))
    }
}
