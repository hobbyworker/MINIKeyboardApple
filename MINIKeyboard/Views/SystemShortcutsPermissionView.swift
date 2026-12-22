import AppKit
import SwiftUI

/// Says what the Accessibility permission would add to typing keys — the shortcuts macOS keeps for itself — and opens
/// System Settings at it. Nothing more: the app works the same without it, so it is never asked for or warned about,
/// and it shows only when the user asks for it. It closes itself once the permission is given.
struct SystemShortcutsPermissionView: View {
    static let windowID = "systemShortcutsPermission"

    /// Set by the link under Type on Keyboard just before it opens this window. Whatever else shows the window — macOS
    /// bringing back the windows that were open when the app last quit — finds it unset, and the window closes at once.
    @MainActor static var isRequested = false

    @Environment(\.dismissWindow) private var dismissWindow
    private let appName = AppDisplayName.current

    var body: some View {
        VStack(spacing: 14) {
            // Decorative; the title carries the message.
            Image(systemName: "accessibility")
                .font(.system(size: 34))
                .foregroundStyle(.tint)
                .accessibilityHidden(true)
            Text("Type macOS Shortcuts Too")
                .font(.title3.weight(.semibold))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text("While Type on Keyboard is on and \(appName) is in front, it can turn off the shortcuts macOS keeps for itself, such as ⌘Tab, ⌘Space and ⇧⌘3, so they go to the selected key too. macOS allows that only for apps with the \(AccessibilityPermission.name) permission.")
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            // The pane itself is not named — the button opens it directly, so the text only says what to do there, as
            // this Mac's macOS does it.
            PermissionSteps(steps: AccessibilityPermission.steps(appName: appName))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            if let warning = AccessibilityPermission.warning(appName: appName) {
                warning
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button("Open Privacy Settings") { SystemShortcuts.openPrivacySettings() }
                .keyboardShortcut(.defaultAction)
                .controlSize(.large)
                .padding(.top, 4)
            Text("You don’t have to turn it on: those shortcuts can always be chosen from the keys on screen. They work as usual again once Type on Keyboard is off or you switch to another app.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(24)
        .frame(width: 420)
        .background(NotRestored())
        .onAppear {
            if !Self.isRequested {
                dismissWindow(id: Self.windowID)
            }
            Self.isRequested = false
        }
        // macOS tells no one when the permission changes, so it is read every second — only while this is open.
        .task {
            while !Task.isCancelled {
                if SystemShortcuts.areAllowed {
                    dismissWindow(id: Self.windowID)
                    return
                }
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }
}

/// How to give a permission: one instruction as it is, several as a numbered list — lined up at the start, also where
/// the rest is centered.
struct PermissionSteps: View {
    let steps: [Text]

    var body: some View {
        if steps.count == 1, let step = steps.first {
            step
        } else {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(steps.indices, id: \.self) { index in
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(verbatim: "\(index + 1).")
                            .monospacedDigit()
                        steps[index]
                    }
                }
            }
            .multilineTextAlignment(.leading)
        }
    }
}

/// Keeps macOS from bringing the window back the next time the app opens.
private struct NotRestored: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView { WindowView() }
    func updateNSView(_ nsView: NSView, context: Context) {}

    private final class WindowView: NSView {
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            window?.isRestorable = false
        }
    }
}
