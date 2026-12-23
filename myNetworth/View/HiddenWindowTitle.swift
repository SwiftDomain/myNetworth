//
//  HiddenWindowTitle.swift
//  myNetworth
//

import SwiftUI

extension View {
    /// Hides the title in the Mac window's title bar. Each screen shows its own, and the one in the
    /// title bar kept the name of the last sheet after it closed.
    @ViewBuilder
    func hiddenWindowTitle() -> some View {
        #if targetEnvironment(macCatalyst)
        background(WindowTitleHider())
        #else
        self
        #endif
    }
}

#if targetEnvironment(macCatalyst)
private struct WindowTitleHider: UIViewRepresentable {
    func makeUIView(context: Context) -> HiderView {
        HiderView()
    }

    func updateUIView(_ uiView: HiderView, context: Context) {}

    final class HiderView: UIView {
        override func didMoveToWindow() {
            super.didMoveToWindow()
            window?.windowScene?.titlebar?.titleVisibility = .hidden
        }
    }
}
#endif
