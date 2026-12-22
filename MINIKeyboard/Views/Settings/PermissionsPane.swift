#if !APP_STORE
import AppKit
import IOKit.hid
import SwiftUI

/// Settings ▸ Permissions: what macOS lets the app do, each with what it is for and how to give it on this Mac's macOS.
/// Accessibility only adds to Type on Keyboard (`SystemShortcuts`) and is never warned about. Input Monitoring opens a
/// 884x keyboard whose settings share a HID device with its keys — not the 514C:8850, whose settings have a vendor-only
/// one — and shows only once the app has asked for it, when such a keyboard didn't open without it; so most people never
/// meet it. Both are read again every second while the pane is on screen: macOS tells no one when
/// they change. Not in the App Store build, which has no Accessibility and, with only a 1189:8890, nothing to show.
struct PermissionsPane: View {
    @State private var inputMonitoring = Self.inputMonitoringAccess
    @State private var accessibilityAllowed = SystemShortcuts.areAllowed
    private let appName = AppDisplayName.current

    private static let inputMonitoringSettings =
        URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent")!

    /// Unknown until the app asks for it, which it does only when a 884x keyboard doesn't open without it.
    private static var inputMonitoringAccess: IOHIDAccessType {
        IOHIDCheckAccess(kIOHIDRequestTypeListenEvent)
    }

    var body: some View {
        Form {
            if inputMonitoring != kIOHIDAccessTypeUnknown {
                let allowed = inputMonitoring == kIOHIDAccessTypeGranted
                Section {
                    PermissionRow(name: InputMonitoringPermission.name, isAllowed: allowed) {
                        NSWorkspace.shared.open(Self.inputMonitoringSettings)
                    }
                } header: {
                    // Already in the user's language — macOS's own name for it.
                    Text(verbatim: InputMonitoringPermission.name)
                } footer: {
                    PermissionNotes {
                        Text("Needed only for 884x keyboards that send their settings through the same connection as their keys. The 1189:8890 and the 514C:8850 don’t need it. \(appName) asks for it only when such a keyboard won’t open without it, and uses it only to talk to that keyboard.")
                        if !allowed {
                            Text("Click Open Privacy Settings and turn on \(appName) in the list that opens.")
                        }
                    }
                }
            }
            Section {
                PermissionRow(name: AccessibilityPermission.name, isAllowed: accessibilityAllowed) {
                    SystemShortcuts.openPrivacySettings()
                }
            } header: {
                Text(verbatim: AccessibilityPermission.name)
            } footer: {
                PermissionNotes {
                    Text("With it, the shortcuts macOS keeps for itself, such as ⌘Tab, ⌘Space and ⇧⌘3, also go to the selected key while Type on Keyboard is on. You don’t have to turn it on: those shortcuts can always be chosen from the keys on screen. \(appName) uses it for nothing else.")
                    if !accessibilityAllowed {
                        PermissionSteps(steps: AccessibilityPermission.steps(appName: appName))
                        if let warning = AccessibilityPermission.warning(appName: appName) {
                            warning
                        }
                    }
                }
            }
        }
        .formStyle(.grouped)
        .task {
            while !Task.isCancelled {
                inputMonitoring = Self.inputMonitoringAccess
                accessibilityAllowed = SystemShortcuts.areAllowed
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }
}

/// Whether macOS gives the app a permission — in green when it does, plainly when it doesn't, never as a warning — and
/// the button to System Settings, also when it does: taking it back is as much the user's choice.
private struct PermissionRow: View {
    let name: String
    let isAllowed: Bool
    let open: () -> Void

    var body: some View {
        HStack {
            if isAllowed {
                Label("\(name) permission granted", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            } else {
                Label("Not turned on", systemImage: "circle")
                    .foregroundStyle(.secondary)
            }
            Spacer()
            // Its words stay whole in every language; the permission's name wraps instead.
            Button("Open Privacy Settings", action: open)
                .fixedSize()
        }
    }
}

/// A section's notes under it, one paragraph each.
private struct PermissionNotes<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            content
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
    }
}
#endif
