//
//  DeviceWording.swift
//  myNetworth
//

/// Words that differ between the iPhone and the Mac.
nonisolated struct DeviceWording {
    let isMac: Bool

    #if targetEnvironment(macCatalyst)
    static let current = DeviceWording(isMac: true)
    #else
    static let current = DeviceWording(isMac: false)
    #endif

    var device: String { isMac ? "Mac" : "iPhone" }
    var biometrics: String { isMac ? "Touch ID" : "Face ID" }
    var biometricsSymbol: String { isMac ? "touchid" : "faceid" }
    /// The first word of a hint, such as "Tap a method to see its payoff order."
    var tap: String { isMac ? "Click" : "Tap" }
    var systemSettings: String { isMac ? "System Settings" : "iOS Settings" }
}
