import AppKit
import ApplicationServices
import Carbon.HIToolbox

/// The shortcuts macOS keeps for itself — ⌘Tab, ⌘Space, ⇧⌘3 … — turned off while keys are typed, so they come to the
/// window like the others. macOS allows it only with the Accessibility permission; without it nothing changes, and
/// the app only says so (`SystemShortcutsPermissionView`) — the permission is the user's choice, asked for only when
/// the user clicks Open Privacy Settings.
///
/// macOS undoes it by itself whenever the app is not in front, and when it quits. The shortcuts of Accessibility
/// (VoiceOver's and the like) are left on, and so is Force Quit (⌥⌘Esc), which isn't one of these.
@MainActor
enum SystemShortcuts {
    /// Whether the app has the permission. macOS tells no one when it changes: read it again when it may have.
    /// Never in the App Store build, whose sandbox the permission doesn't reach.
    static var areAllowed: Bool {
        #if APP_STORE
        false
        #else
        AXIsProcessTrusted()
        #endif
    }

    /// Turns them off, if the app has the permission — until `turnOn` is given what this returns.
    static func turnOff() -> UnsafeMutableRawPointer? {
        guard areAllowed else { return nil }
        return PushSymbolicHotKeyMode(OptionBits(kHIHotKeyModeAllDisabledExceptUniversalAccess))
    }

    static func turnOn(_ token: UnsafeMutableRawPointer) {
        PopSymbolicHotKeyMode(token)
    }

    /// Asks macOS for the permission, then opens System Settings at its list — only ever on the user's click. Up to
    /// macOS 27.2 asking may bring macOS's own window ("would like to control this Mac…"). From 27.3 macOS shows that
    /// window only to apps with the assistive-technology entitlement; asking, like the app's first check
    /// (`areAllowed`), then only puts the app under + ▸ Recently Requested, if it isn't there.
    static func openPrivacySettings() {
        #if !APP_STORE
        // The documented key's value: `kAXTrustedCheckOptionPrompt` itself is a mutable C global Swift 6 won't read.
        _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
        #endif
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
        else { return }
        NSWorkspace.shared.open(url)
    }
}
