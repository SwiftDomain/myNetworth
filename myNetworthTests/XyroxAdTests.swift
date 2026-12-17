//
//  XyroxAdTests.swift
//  myNetworthTests
//
//  The XYROX house ad: what it says, where it leads, when the launch splash shows, and that its
//  mark stays readable on this app's cards.
//

import Foundation
import SwiftUI
import Testing
@testable import myNetworth

@MainActor
@Suite("XYROX ad")
struct XyroxAdTests {

    @Test("Names this app by the name under its icon")
    func namesThisApp() {
        // With no display name set, the home screen shows the bundle name.
        let info = Bundle.main.infoDictionary ?? [:]
        let nameUnderIcon = (info["CFBundleDisplayName"] ?? info["CFBundleName"]) as? String
        #expect(XyroxAd.appName == nameUnderIcon)
    }

    @Test("Opens the English site by default")
    func opensTheEnglishSiteByDefault() {
        #expect(XyroxAd.url(preferredLanguages: ["en-US"]).absoluteString == "https://xyrox.ai")
        #expect(XyroxAd.url(preferredLanguages: []).absoluteString == "https://xyrox.ai")
        #expect(XyroxAd.url(preferredLanguages: ["en-ES"]).absoluteString == "https://xyrox.ai")
    }

    @Test("Opens the Spanish site when the device's first language is Spanish")
    func opensTheSpanishSiteForSpanishFirstDevices() {
        for language in ["es", "es-MX", "es-US", "es-419"] {
            #expect(XyroxAd.url(preferredLanguages: [language, "en-US"]).absoluteString == "https://xyrox.ai/es/")
        }
    }

    @Test("The launch splash skips the very first launch, and DEBUG screenshots")
    func launchSplashSkipsTheFirstLaunch() {
        #expect(XyroxAd.showsAtLaunch(hasLaunchedBefore: true))
        #expect(!XyroxAd.showsAtLaunch(hasLaunchedBefore: false))    // first launch: Quick Start instead
        #expect(!XyroxAd.showsAtLaunch(hasLaunchedBefore: true, skipRequested: true))
    }

    @Test("Remembers the first launch, reading the flag before setting it")
    func recordsTheFirstLaunch() throws {
        let suiteName = "XyroxAdTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        #expect(!XyroxAd.recordLaunch(in: defaults))
        #expect(XyroxAd.recordLaunch(in: defaults))
        #expect(XyroxAd.recordLaunch(in: defaults))
    }

    @Test("The launch splash lasts four seconds")
    func launchSplashLastsFourSeconds() {
        #expect(XyroxAd.launchDuration == .seconds(4))
    }

    /// The cards are translucent white over the background gradient, so this measures them over the
    /// gradient's lighter end, the hardest case for a light mark.
    @Test("The mark keeps 3:1 on the tiles it sits on", arguments: [ColorScheme.light, .dark])
    func markKeepsThreeToOne(in colorScheme: ColorScheme) {
        var environment = EnvironmentValues()
        environment.colorScheme = colorScheme
        func resolved(_ color: Color) -> Color.Resolved { color.resolve(in: environment) }

        let card = resolved(Theme.cardBackground).composited(over: resolved(Theme.mainGradient2))
        let tiles = [
            "splash tile (card)": card,
            "Home card tile (background)": resolved(Theme.mainGradient1),
        ]
        for (tile, backdrop) in tiles {
            for (name, swatch) in [("ink", Theme.xyroxInk), ("blue", Theme.xyroxBlue)] {
                let ratio = contrastRatio(resolved(swatch), backdrop)
                #expect(ratio >= 3, "XYROX \(name) on the \(tile) in \(colorScheme): \(ratio)")
            }
        }
    }
}

// MARK: - WCAG contrast

/// WCAG contrast ratio of two opaque colors: (L1 + 0.05) / (L2 + 0.05), lighter over darker.
private func contrastRatio(_ a: Color.Resolved, _ b: Color.Resolved) -> Double {
    let (la, lb) = (a.relativeLuminance, b.relativeLuminance)
    return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
}

private extension Color.Resolved {
    /// WCAG relative luminance from the color's sRGB components.
    var relativeLuminance: Double {
        func linear(_ channel: Float) -> Double {
            let c = Double(channel)
            return c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
    }

    /// This color painted over an opaque one, blended in sRGB as the screen does.
    func composited(over backdrop: Color.Resolved) -> Color.Resolved {
        func blend(_ top: Float, _ bottom: Float) -> Float { top * opacity + bottom * (1 - opacity) }
        return Color.Resolved(
            colorSpace: .sRGB,
            red: blend(red, backdrop.red),
            green: blend(green, backdrop.green),
            blue: blend(blue, backdrop.blue)
        )
    }
}
