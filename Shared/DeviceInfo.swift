import Darwin
import Foundation

struct DeviceInfo: Sendable {
    let displayName: String
    let symbolName: String
    let addWidgetInstructions: String

    static var current: DeviceInfo {
        #if os(macOS)
        let model = sysctlString("hw.model") ?? "Mac"
        let instructions = "Right-click your desktop, choose Edit Widgets…, and search for Last Restart."
        if model.hasPrefix("MacBook") {
            return DeviceInfo(displayName: "MacBook", symbolName: "laptopcomputer", addWidgetInstructions: instructions)
        } else if model.hasPrefix("iMac") {
            return DeviceInfo(displayName: "iMac", symbolName: "desktopcomputer", addWidgetInstructions: instructions)
        } else if model.hasPrefix("Macmini") {
            return DeviceInfo(displayName: "Mac mini", symbolName: "macmini", addWidgetInstructions: instructions)
        } else if model.hasPrefix("MacStudio") {
            return DeviceInfo(displayName: "Mac Studio", symbolName: "macstudio", addWidgetInstructions: instructions)
        } else if model.hasPrefix("MacPro") {
            return DeviceInfo(displayName: "Mac Pro", symbolName: "macpro.gen3", addWidgetInstructions: instructions)
        } else {
            return DeviceInfo(displayName: "Mac", symbolName: "desktopcomputer", addWidgetInstructions: instructions)
        }
        #elseif os(iOS)
        let model = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"]
            ?? sysctlString("hw.machine")
            ?? "iPhone"
        if model.hasPrefix("iPad") {
            return DeviceInfo(
                displayName: "iPad",
                symbolName: "ipad",
                addWidgetInstructions: "Touch and hold your Home Screen or Lock Screen, tap Edit → Add Widget, and search for Last Restart."
            )
        } else {
            return DeviceInfo(
                displayName: "iPhone",
                symbolName: "iphone",
                addWidgetInstructions: "Touch and hold your Home Screen or Lock Screen, tap Edit → Add Widget, and search for Last Restart."
            )
        }
        #else
        return DeviceInfo(
            displayName: "Device",
            symbolName: "power",
            addWidgetInstructions: "Open the widget gallery and search for Last Restart."
        )
        #endif
    }

    private static func sysctlString(_ name: String) -> String? {
        var size = 0
        guard sysctlbyname(name, nil, &size, nil, 0) == 0, size > 0 else {
            return nil
        }
        var buffer = [CChar](repeating: 0, count: size)
        guard sysctlbyname(name, &buffer, &size, nil, 0) == 0 else {
            return nil
        }
        return String(cString: buffer)
    }
}
