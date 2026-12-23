//
//  DeviceWordingTests.swift
//  myNetworthTests
//
//  Words that differ between the iPhone and the Mac.
//

import Testing
@testable import myNetworth

@Suite("Device wording")
struct DeviceWordingTests {

    @Test("Names the iPhone and what it has")
    func namesTheIPhoneAndWhatItHas() {
        let wording = DeviceWording(isMac: false)
        #expect(wording.device == "iPhone")
        #expect(wording.biometrics == "Face ID")
        #expect(wording.biometricsSymbol == "faceid")
        #expect(wording.tap == "Tap")
        #expect(wording.systemSettings == "iOS Settings")
    }

    @Test("Names the Mac and what it has")
    func namesTheMacAndWhatItHas() {
        let wording = DeviceWording(isMac: true)
        #expect(wording.device == "Mac")
        #expect(wording.biometrics == "Touch ID")
        #expect(wording.biometricsSymbol == "touchid")
        #expect(wording.tap == "Click")
        #expect(wording.systemSettings == "System Settings")
    }
}
