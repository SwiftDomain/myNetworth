//
//  TypedAmountTests.swift
//  myNetworthTests
//

import Foundation
import Testing
@testable import myNetworth

@Suite("Typed amount")
struct TypedAmountTests {

    @Test("Separators don't change the amount")
    func addsSeparators() {
        var amount = TypedAmount(1_234)
        amount.text += "567"
        #expect(amount.value == 1_234_567)
        amount.addSeparators()
        #expect(amount.value == 1_234_567)
        #expect(amount.text == 1_234_567.formatted(.number))
    }

    @Test("Deleting every digit leaves it empty, not 0")
    func empties() {
        var amount = TypedAmount(5)
        amount.text = "$"
        amount.addSeparators()
        #expect(amount.value == nil)
        #expect(amount.text == "")
    }

    @Test("Zero shows unless it's hidden")
    func zero() {
        var shown = TypedAmount(nil)
        shown.text = "0"
        shown.addSeparators()
        #expect(shown.value == 0)
        #expect(shown.text == "0")

        var hidden = TypedAmount(0, hidesZero: true)
        #expect(hidden.text == "")
        hidden.text = "0"
        hidden.addSeparators()
        #expect(hidden.text == "")
    }
}
