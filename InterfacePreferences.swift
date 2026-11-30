import UIKit

enum InterfaceMode: String, CaseIterable {
    case legacy = "Legacy"
    case modern = "Modern"
}

enum KeyboardStyle: String, CaseIterable {
    case systemDefault = "System Default"
    case ios18Style = "iOS 18 Style"
    case legacyStyle = "Legacy Style"
}

/// The visual mode is an in-app preference. It does not change the OS keyboard globally.
final class InterfacePreferences {
    private let defaults = UserDefaults.standard

    var interfaceMode: InterfaceMode {
        get {
            let raw = defaults.string(forKey: "neonrush.interface.mode") ?? InterfaceMode.legacy.rawValue
            return InterfaceMode(rawValue: raw) ?? .legacy
        }
        set { defaults.set(newValue.rawValue, forKey: "neonrush.interface.mode") }
    }

    var keyboardStyle: KeyboardStyle {
        get {
            let raw = defaults.string(forKey: "neonrush.keyboard.style") ?? KeyboardStyle.systemDefault.rawValue
            return KeyboardStyle(rawValue: raw) ?? .systemDefault
        }
        set { defaults.set(newValue.rawValue, forKey: "neonrush.keyboard.style") }
    }
}
