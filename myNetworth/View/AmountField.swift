//
//  AmountField.swift
//  myNetworth
//

import SwiftUI

/// A text field for a whole amount, adding separators when typing pauses.
struct AmountField: View {
    let title: LocalizedStringKey
    @Binding var amount: TypedAmount
    var prompt = Text("0")

    var body: some View {
        TextField(title, text: $amount.text, prompt: prompt)
            .keyboardType(.numberPad)
            .task(id: amount.text) {
                // Rewriting the text while digits are still coming in loses some of them.
                try? await Task.sleep(for: .milliseconds(400))
                guard !Task.isCancelled else { return }
                amount.addSeparators()
            }
            .accessibilityLabel(title)
    }
}
