//
//  XyroxAd.swift
//  myNetworth
//
//  The house ad for XYROX, the company that makes myNetworth: a 4-second splash when the app opens
//  and a small card at the bottom of Home. No ad network, no tracking, no network calls: both are
//  links to xyrox.ai.
//

import SwiftUI

/// What the XYROX ad says, where it leads, and when the launch splash shows. The app has no paid
/// tier, so everyone sees the ad.
nonisolated enum XyroxAd {
    /// The name under the app's icon, which the ad says XYROX makes. ("Net Worth" is the widget's.)
    static let appName = "myNetworth"

    /// How long the launch splash stays up unless skipped.
    static let launchDuration: Duration = .seconds(4)

    /// Set after the first launch, so the splash never meets a new user before Quick Start does.
    static let hasLaunchedBeforeKey = "xyroxAd.hasLaunchedBefore"

    /// Whether this launch opens with the splash: never on the app's very first launch. `skipRequested`
    /// is the DEBUG `-skipLaunchAd YES` argument, for screenshots.
    static func showsAtLaunch(hasLaunchedBefore: Bool, skipRequested: Bool = false) -> Bool {
        hasLaunchedBefore && !skipRequested
    }

    /// Whether the app had launched before this launch, which it then records.
    static func recordLaunch(in defaults: UserDefaults = .standard) -> Bool {
        let hasLaunchedBefore = defaults.bool(forKey: hasLaunchedBeforeKey)
        defaults.set(true, forKey: hasLaunchedBeforeKey)
        return hasLaunchedBefore
    }

    /// xyrox.ai, or its Spanish version when the device's first language is Spanish.
    static func url(preferredLanguages: [String] = Locale.preferredLanguages) -> URL {
        let isSpanish = preferredLanguages.first
            .map { Locale.Language(identifier: $0).languageCode == .spanish } ?? false
        return URL(string: isSpanish ? "https://xyrox.ai/es/" : "https://xyrox.ai")!
    }
}

// MARK: - Card

/// The ad at the bottom of Home: the XYROX mark, a "From the makers of myNetworth" line over what
/// XYROX does, and an arrow that says it leaves the app.
struct XyroxAdCard: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Link(destination: XyroxAd.url()) {
            Group {
                if dynamicTypeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            tile
                            Spacer()
                            arrow
                        }
                        copy
                    }
                } else {
                    HStack(spacing: 14) {
                        tile
                        copy
                        Spacer(minLength: 8)
                        arrow
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Theme.cardBackground)
            .clipShape(.rect(cornerRadius: 16))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("From the makers of \(XyroxAd.appName). XYROX: websites, apps and AI for your business. Opens xyrox.ai.")
    }

    /// The mark sits in the app's own background navy: on the card's lighter surfaces XYROX's blue
    /// would drop under 3:1 at the bottom of the gradient.
    private var tile: some View {
        XyroxMark()
            .frame(width: 40, height: 40)
            .background(Theme.mainGradient1, in: .rect(cornerRadius: 10))
    }

    private var copy: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("From the makers of \(XyroxAd.appName)")
                .font(.caption)
                .foregroundStyle(Theme.textSecondary)
            Text("Websites, apps & AI for your business")
                .font(.headline)
                .foregroundStyle(Theme.textPrimary)
        }
        .multilineTextAlignment(.leading)
    }

    private var arrow: some View {
        Image(systemName: "arrow.up.right")
            .font(.caption)
            .foregroundStyle(Theme.textSecondary)
            .accessibilityHidden(true)
    }
}

// MARK: - Launch splash

/// Shown over the whole app for `XyroxAd.launchDuration` when it opens, on every launch but the
/// first. Home loads underneath, so it is ready the moment this fades.
struct XyroxLaunchAd: View {
    let onFinish: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: CGFloat = 0

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Button("Skip", action: onFinish)
                    .buttonStyle(.plain)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .padding(.horizontal, 16)
                    .frame(minHeight: 36)
                    .background(Theme.cardBackground, in: .capsule)
                    .frame(minHeight: 44)
                    .contentShape(.rect)
                    .accessibilityLabel("Skip ad")
            }
            .padding(.horizontal, 20)

            // Centered when it fits; at large text sizes it scrolls between Skip and the bar.
            ViewThatFits(in: .vertical) {
                content
                ScrollView {
                    content
                        .padding(.vertical, 16)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // A filling bar shows the 4 seconds; with Reduce Motion on there is no moving bar.
            if !reduceMotion {
                Capsule()
                    .fill(Theme.cardBackground)
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(Theme.accent)
                            .scaleEffect(x: progress, anchor: .leading)
                    }
                    .frame(height: 4)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .accessibilityHidden(true)
            }
        }
        .background {
            Background(bgColor1: Theme.mainGradient1, bgColor2: Theme.mainGradient2)
        }
        .accessibilityAddTraits(.isModal)
        .task {
            if !reduceMotion {
                withAnimation(.linear(duration: Double(XyroxAd.launchDuration.components.seconds))) {
                    progress = 1
                }
            }
            try? await Task.sleep(for: XyroxAd.launchDuration)
            if !Task.isCancelled { onFinish() }
        }
    }

    private var content: some View {
        VStack(spacing: 16) {
            XyroxMark(size: 46)
                .frame(width: 72, height: 72)
                .background(Theme.cardBackground, in: .rect(cornerRadius: 16))
                .padding(.bottom, 4)

            VStack(spacing: 8) {
                Text("From the makers of \(XyroxAd.appName)")
                    .font(.callout)
                    .foregroundStyle(Theme.textSecondary)
                Text("Websites, apps & AI for your business")
                    .font(.title.bold())
                    .foregroundStyle(Theme.textPrimary)
            }
            .multilineTextAlignment(.center)

            Link(destination: XyroxAd.url()) {
                HStack(spacing: 8) {
                    Text("Visit xyrox.ai")
                    Image(systemName: "arrow.up.right")
                        .accessibilityHidden(true)
                }
                .font(.headline)
                .foregroundStyle(Theme.textPrimary)
                .padding(.horizontal, 20)
                .frame(minHeight: 44)
                .background(Theme.cardBackground, in: .capsule)
            }
            .buttonStyle(.plain)
            .padding(.top, 8)
        }
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Mark

/// The XYROX mark, drawn from the brand SVG so the app carries no image for it: an outlined bar and
/// a filled bar crossing as an X.
struct XyroxMark: View {
    var size: CGFloat = 28

    /// Corners in the brand SVG's 64-unit box.
    private static let outline = [CGPoint(x: 8, y: 8), CGPoint(x: 22, y: 8), CGPoint(x: 56, y: 56), CGPoint(x: 42, y: 56)]
    private static let bar = [CGPoint(x: 42, y: 8), CGPoint(x: 56, y: 8), CGPoint(x: 22, y: 56), CGPoint(x: 8, y: 56)]

    var body: some View {
        ZStack {
            // 4.5 units is the stroke XYROX uses for the mark at small sizes; thinner fades out here.
            XyroxPolygon(points: Self.outline)
                .stroke(Theme.xyroxInk, style: StrokeStyle(lineWidth: 4.5 * size / 64, lineJoin: .round))
            XyroxPolygon(points: Self.bar)
                .fill(Theme.xyroxBlue)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// A closed polygon given in a 64-unit box, scaled to fit the rect it is drawn in.
private struct XyroxPolygon: Shape {
    let points: [CGPoint]

    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width, rect.height) / 64
        var path = Path()
        path.addLines(points.map { CGPoint(x: rect.minX + $0.x * scale, y: rect.minY + $0.y * scale) })
        path.closeSubpath()
        return path
    }
}

#Preview("XYROX launch splash") {
    XyroxLaunchAd(onFinish: {})
}

#Preview("XYROX ad card") {
    ZStack {
        Background(bgColor1: Theme.mainGradient1, bgColor2: Theme.mainGradient2)
        XyroxAdCard()
            .padding()
    }
}
