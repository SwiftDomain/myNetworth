//
//  AmountFieldTests.swift
//  myNetworthTests
//
//  Types into the real field, at different speeds, to check no digits go missing.
//

import SwiftUI
import Testing
import UIKit
@testable import myNetworth

@MainActor
@Suite("Amount field", .serialized)
struct AmountFieldTests {

    @MainActor
    @Observable
    final class Model {
        var amount = TypedAmount(nil)
    }

    private struct Host: View {
        @Bindable var model: Model

        var body: some View {
            AmountField(title: "Amount", amount: $model.amount)
        }
    }

    private func textField(in view: UIView) -> UITextField? {
        view as? UITextField ?? view.subviews.lazy.compactMap { textField(in: $0) }.first
    }

    @Test("Keeps every digit, however fast they're typed", arguments: [0, 5, 20, 410, 415])
    func keepsEveryDigit(milliseconds: Int) async throws {
        let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        let model = Model()
        window.rootViewController = UIHostingController(rootView: Host(model: model))
        window.makeKeyAndVisible()
        defer { window.isHidden = true }
        try await Task.sleep(for: .milliseconds(200))

        let field = try #require(textField(in: window))
        field.becomeFirstResponder()
        for digit in "1234567" {
            field.insertText(String(digit))
            try await Task.sleep(for: .milliseconds(milliseconds))
        }
        #expect(model.amount.value == 1_234_567)

        // The separators are added once typing pauses, or a pause later if a digit landed during it.
        try await Task.sleep(for: .milliseconds(1200))
        #expect(field.text == 1_234_567.formatted(.number))
    }
}
