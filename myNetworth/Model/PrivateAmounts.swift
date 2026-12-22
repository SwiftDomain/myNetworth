//
//  PrivateAmounts.swift
//  myNetworth
//
//  Shared by the app and its widgets.
//

import Charts
import SwiftUI

extension View {
    /// Covers an amount while Hide Amounts is on, on screen and for VoiceOver.
    ///
    /// Use this rather than `privacySensitive()`, which only covers it on screen: VoiceOver still
    /// reads the amount when it's part of a button, a combined element or a plain string.
    func privateAmount(_ isPrivate: Bool = true) -> some View {
        modifier(PrivateAmount(isPrivate: isPrivate))
    }

    /// Keeps VoiceOver from reading a chart's values while Hide Amounts is on.
    func privateChart() -> some View {
        modifier(PrivateChart())
    }

    /// `privateChart()` for a chart with a value axis, whose scale would give the amounts away.
    func privateChartAxis() -> some View {
        modifier(PrivateChartAxis())
    }
}

private struct PrivateAmount: ViewModifier {
    let isPrivate: Bool
    @Environment(\.redactionReasons) private var redactionReasons

    func body(content: Content) -> some View {
        content
            .privacySensitive(isPrivate)
            // On the amount's own element, the label below would be masked along with the amount.
            .accessibilityElement(children: .combine)
            .accessibilityLabel(
                Text("Amount hidden"),
                isEnabled: isPrivate && redactionReasons.contains(.privacy)
            )
    }
}

private struct PrivateChart: ViewModifier {
    @Environment(\.redactionReasons) private var redactionReasons

    func body(content: Content) -> some View {
        content.accessibilityHidden(redactionReasons.contains(.privacy))
    }
}

private struct PrivateChartAxis: ViewModifier {
    @Environment(\.redactionReasons) private var redactionReasons

    func body(content: Content) -> some View {
        content
            .chartYAxis(redactionReasons.contains(.privacy) ? .hidden : .automatic)
            .privateChart()
    }
}
