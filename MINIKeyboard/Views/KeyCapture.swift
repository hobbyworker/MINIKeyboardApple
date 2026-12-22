import AppKit
import SwiftUI

/// While active, the keys pressed in this view's window go to `keyDown` and `flagsChanged` — with the key code and the
/// device-dependent modifier flags — instead of to the window: shortcuts included, so ⌘S can be typed into a key.
/// Repeats of a key held down are dropped. `focusLost` tells when the window stops being key. While the window is key,
/// the shortcuts macOS keeps for itself come here too, if the app may have them (`SystemShortcuts`).
struct KeyCapture: NSViewRepresentable {
    var isActive: Bool
    var keyDown: (UInt16, UInt) -> Void
    var flagsChanged: (UInt16, UInt) -> Void
    var focusLost: () -> Void

    func makeNSView(context: Context) -> CaptureView {
        CaptureView()
    }

    func updateNSView(_ view: CaptureView, context: Context) {
        view.keyDown = keyDown
        view.flagsChanged = flagsChanged
        view.focusLost = focusLost
        view.isActive = isActive
    }

    static func dismantleNSView(_ view: CaptureView, coordinator: ()) {
        view.isActive = false
    }

    final class CaptureView: NSView {
        var keyDown: (UInt16, UInt) -> Void = { _, _ in }
        var flagsChanged: (UInt16, UInt) -> Void = { _, _ in }
        var focusLost: () -> Void = {}
        private var monitor: Any?
        private var keyChanges: [any NSObjectProtocol] = []
        private var shortcutsOff: UnsafeMutableRawPointer?

        var isActive = false {
            didSet {
                guard isActive != oldValue else { return }
                if isActive { install() } else { remove() }
            }
        }

        private func install() {
            keyChanges = [
                whenWindow(NSWindow.didResignKeyNotification) { view in
                    view.holdShortcuts(false)
                    view.focusLost()
                },
                // Also when the permission was given meanwhile, in System Settings.
                whenWindow(NSWindow.didBecomeKeyNotification) { $0.holdShortcuts(true) },
            ]
            holdShortcuts(window?.isKeyWindow == true)
            monitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .flagsChanged]) { [weak self] event in
                let keyCode = event.keyCode
                let flags = event.modifierFlags.rawValue
                let isKeyDown = event.type == .keyDown
                let isRepeat = isKeyDown && event.isARepeat
                let windowNumber = event.windowNumber
                let taken = MainActor.assumeIsolated { () -> Bool in
                    guard let self, self.isActive, windowNumber == self.window?.windowNumber else { return false }
                    if isKeyDown {
                        if !isRepeat { self.keyDown(keyCode, flags) }
                    } else {
                        self.flagsChanged(keyCode, flags)
                    }
                    return true
                }
                return taken ? nil : event
            }
        }

        private func remove() {
            if let monitor { NSEvent.removeMonitor(monitor) }
            monitor = nil
            keyChanges.forEach(NotificationCenter.default.removeObserver)
            keyChanges = []
            holdShortcuts(false)
            // A modifier let go from here on — while a save is under way, say — doesn't come here.
            focusLost()
        }

        private func holdShortcuts(_ hold: Bool) {
            if hold, shortcutsOff == nil {
                shortcutsOff = SystemShortcuts.turnOff()
            } else if !hold, let shortcutsOff {
                SystemShortcuts.turnOn(shortcutsOff)
                self.shortcutsOff = nil
            }
        }

        /// Calls `action` whenever this view's window posts `name`.
        private func whenWindow(_ name: Notification.Name, _ action: @escaping @MainActor (CaptureView) -> Void)
            -> any NSObjectProtocol {
            NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { [weak self] note in
                let posted = (note.object as AnyObject?).map(ObjectIdentifier.init)
                MainActor.assumeIsolated {
                    guard let self, let window = self.window, posted == ObjectIdentifier(window) else { return }
                    action(self)
                }
            }
        }
    }
}
