import Domain

// Keys typed on the Mac's keyboard while `isTypingKeys` is on: each key, with the modifiers held, is added to the
// selected key as the Keys page's keys add it. Modifiers pressed and let go with no key make the key a modifier key.
extension KeyboardEditorViewModel {
    /// A key went down — `keyCode` the Mac's virtual key code, `modifierFlags` the event's flags.
    public func typed(keyCode: UInt16, modifierFlags: UInt) {
        guard isTypingKeys else { return }
        typedKeyWhileHeld = true
        guard let usage = MacKeyCodes.usage(keyCode), capabilities?.takes(key: usage) ?? false else {
            show(.keyNotTaken)
            return
        }
        held = []
        let stroke = KeyStroke(modifiers: MacKeyCodes.modifiers(modifierFlags), key: usage)
        edit { appendStroke.execute(stroke, in: &$0, at: $1) }
    }

    /// The window stopped being key: the modifiers held are forgotten, and make no modifier key when let go. macOS
    /// takes ⌘Tab, ⌘Space and ⌘⌥Esc that way — only ⌘ comes back up here — and modifiers let go in another window
    /// never come up here at all.
    public func typedFocusLost() {
        typedModifiers = []
        typedKeyWhileHeld = false
    }

    /// The modifier flags changed — a modifier, or Caps Lock, went down or up.
    public func typedModifiersChanged(keyCode: UInt16, modifierFlags: UInt) {
        guard isTypingKeys else { return }
        if keyCode == MacKeyCodes.capsLock {
            typed(keyCode: keyCode, modifierFlags: modifierFlags)
            return
        }
        let modifiers = MacKeyCodes.modifiers(modifierFlags)
        if modifiers.isEmpty {
            let pressed = typedModifiers
            let keyWent = typedKeyWhileHeld
            typedModifiers = []
            typedKeyWhileHeld = false
            guard !pressed.isEmpty, !keyWent else { return }
            held = []
            edit { appendStroke.execute(KeyStroke(modifiers: pressed, key: 0), in: &$0, at: $1) }
        } else {
            // The first modifier down starts afresh: a key typed before it was not typed while it was held.
            if typedModifiers.isEmpty { typedKeyWhileHeld = false }
            typedModifiers.formUnion(modifiers)
        }
    }
}
