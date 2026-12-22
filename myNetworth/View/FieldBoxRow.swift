//
//  FieldBoxRow.swift
//  myNetworth
//

import SwiftUI

/// A form row with its field in an outlined box, so it doesn't look read-only.
/// Give a text field's row a tap gesture that focuses the box: the whole row is tappable.
struct FieldBoxRow<Content: View>: View {
    private let title: LocalizedStringKey
    private let isFocused: Bool
    private let hasError: Bool
    private let content: Content

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric private var boxWidth: CGFloat

    init(
        title: LocalizedStringKey,
        isFocused: Bool = false,
        hasError: Bool = false,
        width: CGFloat = 130,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.isFocused = isFocused
        self.hasError = hasError
        self.content = content()
        _boxWidth = ScaledMetric(wrappedValue: width, relativeTo: .title3)
    }

    var body: some View {
        // Large text needs the box on a line of its own.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 12))

        layout {
            Text(title)
                .frame(maxWidth: .infinity, alignment: .leading)
                // The box says the same thing.
                .accessibilityHidden(true)

            HStack(spacing: 4) {
                content
            }
            .font(.title3.weight(.semibold).monospacedDigit())
            .multilineTextAlignment(.trailing)
            .padding(.horizontal, 12)
            .frame(maxWidth: boxWidth)
            .frame(minHeight: 46)
            .background(Color.blue.opacity(isFocused ? 0 : 0.08), in: .rect(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(hasError ? .red : .blue, lineWidth: isFocused || hasError ? 2.5 : 1.5)
            }
        }
        .contentShape(.rect)
    }
}
