//
//  Theme.swift
//  myNetworth
//

import SwiftUI

/// Semantic color definitions for the app.
enum Theme {
    // Background gradients
    static let mainGradient1 = Color("bgMain1")
    static let mainGradient2 = Color("bgMain2")
    static let assetGradient1 = Color("bgAsset1")
    static let assetGradient2 = Color("bgAsset2")
    static let liabilityGradient1 = Color("bgLiability1")
    static let liabilityGradient2 = Color("bgLiability2")

    // Semantic
    static let positiveAmount = Color.green
    static let negativeAmount = Color.red
    /// Behind white text that says something typed needs fixing. Red text is hard to read on the blue cards.
    static let errorBackground = Color(red: 0xC8 / 255, green: 0x10 / 255, blue: 0x2E / 255)
    /// Around the box that needs fixing, light enough to stand out on the blue cards.
    static let errorBorder = Color(red: 1.0, green: 0x6B / 255, blue: 0x6B / 255)
    static let accent = Color.accentColor
    /// Links on the dark cards, light enough to read on the blue background.
    static let link = Color(red: 0.45, green: 0.75, blue: 1.0)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.7)
    /// Placeholder text on the dark cards: the system's dark-appearance placeholder color, in every appearance.
    static let placeholder = Color(UIColor.placeholderText.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark)))
    static let cardBackground = Color.white.opacity(0.1)
    static let cardBorder = Color.blue.opacity(0.3)
    static let subtleBackground = Color.white.opacity(0.05)

    // XYROX's brand colors, for its mark in the house ad (XyroxAd.swift) and nowhere else. These are
    // XYROX's dark-appearance values, used in both appearances: this app's surfaces are dark navy in
    // light mode too, where XYROX's light ink (#0E1116) and blue (#0F62FE) fall under 2.5:1.
    static let xyroxInk = Color(red: 0xF5 / 255, green: 0xF6 / 255, blue: 0xF8 / 255)   // #F5F6F8
    static let xyroxBlue = Color(red: 0x78 / 255, green: 0xA9 / 255, blue: 0xFF / 255)  // #78A9FF
}
