//
//  GoalEditor.swift
//  myNetworth
//

import SwiftUI

/// Adds a goal, or changes one.
struct GoalEditor: View {
    var viewModel: NetWorthViewModel
    /// The goal to change, or nil for a new one.
    private let goal: Goal?
    @Environment(\.dismiss) private var dismiss

    private enum Field {
        case title, amount
    }

    @FocusState private var focusedField: Field?
    @State private var title: String
    @State private var amount: TypedAmount
    @State private var goalType: String
    @State private var hasTargetDate: Bool
    @State private var targetDate: Date

    private static let boxWidth: CGFloat = 190

    init(viewModel: NetWorthViewModel, goal: Goal? = nil) {
        self.viewModel = viewModel
        self.goal = goal
        let nextYear = Calendar.current.date(byAdding: .year, value: 1, to: .now) ?? .now
        _title = State(initialValue: goal?.title ?? "")
        _amount = State(initialValue: TypedAmount(goal?.targetAmount))
        _goalType = State(initialValue: goal?.goalType ?? "netWorth")
        _hasTargetDate = State(initialValue: goal?.hasTargetDate ?? true)
        _targetDate = State(initialValue: goal.flatMap { $0.hasTargetDate ? $0.targetDate : nil } ?? nextYear)
    }

    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var isDebtGoal: Bool { goalType == "liability" }

    private var isValid: Bool {
        // A debt goal of 0 means debt-free; other goals need a positive target.
        guard let target = amount.value else { return false }
        return !trimmedTitle.isEmpty && (isDebtGoal || target > 0)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    FieldBoxRow(title: "Name", isFocused: focusedField == .title, width: Self.boxWidth) {
                        TextField("Name", text: $title, prompt: Text("Reach $500K"))
                            .focused($focusedField, equals: .title)
                            .submitLabel(.next)
                            .accessibilityLabel("Name")
                            .onSubmit { focusedField = .amount }
                    }
                    .onTapGesture { focusedField = .title }

                    FieldBoxRow(title: "Target amount", isFocused: focusedField == .amount, width: Self.boxWidth) {
                        Text(NetWorthViewModel.currencySymbol(for: viewModel.currencyCode))
                            .accessibilityHidden(true)
                        AmountField(title: "Target amount", amount: $amount)
                            .focused($focusedField, equals: .amount)
                    }
                    .onTapGesture { focusedField = .amount }

                    FieldBoxRow(title: "Goal type", width: Self.boxWidth) {
                        Picker("Goal type", selection: $goalType) {
                            Text("Net Worth").tag("netWorth")
                            Text("Total Assets").tag("asset")
                            Text("Total Liabilities").tag("liability")
                        }
                        .labelsHidden()
                        // The default gray looks read-only.
                        .tint(.primary)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                } footer: {
                    if isDebtGoal {
                        Text("Progress counts down from your debt today to the target amount. Enter 0 to aim for debt-free.")
                    }
                }

                Section {
                    Toggle("Target date", isOn: $hasTargetDate)

                    if hasTargetDate {
                        FieldBoxRow(title: "Date", width: Self.boxWidth) {
                            DatePicker("Date", selection: $targetDate, displayedComponents: .date)
                                .labelsHidden()
                                .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                    }
                } footer: {
                    if !hasTargetDate {
                        Text("Without a date, the goal shows when you'd reach it at your current pace.")
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(goal == nil ? "New Goal" : "Edit Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(!isValid)
                }
            }
        }
    }

    private func save() {
        guard let targetAmount = amount.value else { return }
        if let goal {
            viewModel.updateGoal(
                goal,
                title: trimmedTitle,
                targetAmount: targetAmount,
                targetDate: hasTargetDate ? targetDate : nil,
                goalType: goalType
            )
        } else {
            let newGoal = Goal(
                title: trimmedTitle,
                targetAmount: targetAmount,
                targetDate: hasTargetDate ? targetDate : .distantFuture,
                goalType: goalType
            )
            newGoal.hasTargetDate = hasTargetDate
            viewModel.addGoal(newGoal)
        }
        dismiss()
    }
}
