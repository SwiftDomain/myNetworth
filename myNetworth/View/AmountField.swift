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
                // Rewriting the text while digits are still coming in loses some of them. A digit can
                // land before this task is cancelled or restarted for it, so check for one too.
                var typed: String
                repeat {
                    typed = amount.text
                    try? await Task.sleep(for: .milliseconds(400))
                    guard !Task.isCancelled else { return }
                } while amount.text != typed
                amount.addSeparators()
            }
            .accessibilityLabel(title)
    }
}
