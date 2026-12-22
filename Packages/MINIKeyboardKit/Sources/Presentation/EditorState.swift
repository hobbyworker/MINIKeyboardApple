import Foundation
import Domain

/// The pages of actions a key can be given.
public enum EditorTab: String, CaseIterable, Identifiable, Sendable {
    case keys, media, mouse, lighting, delay

    public var id: String { rawValue }
}

/// A transfer with the keyboard under way.
public enum Activity: Hashable, Sendable {
    case identifying, reading, saving
}

/// A message that comes and goes.
public enum Notice: Hashable, Sendable {
    /// Saved; to a simulated keyboard when `simulated` — nothing went to a real one.
    case saved(simulated: Bool)
    /// Saved, but some changes read back otherwise; they stay unsaved.
    case savedButDiffers
    /// Saved, but reading back to check failed.
    case savedButUnchecked
    case readComplete
    /// Read, but some controls' answers didn't come; they show what they did before.
    case readIncomplete
    case nothingToSave
    case identifyFailed
    case readFailed
    /// Reading failed, or came back short, in a format the keyboard may not take — the user's choice, or a guess it
    /// answered no read in: Keyboard Information has the way to change it.
    case readFailedTryOtherFormat
    /// The keyboard answered with a type the app hasn't been tried on.
    case untestedFirmware(type: Int)
    /// The IOReturn code of the failed write.
    case writeFailed(Int32)
    case keyboardGone
    case full(Int)
    case selectControlFirst
    /// The controls dragged don't all land on controls of the keyboard there.
    case cannotMoveThere
    /// A key typed on the Mac's keyboard that the keyboard isn't given, or that the app has no usage for.
    case keyNotTaken
    case modifiersOnlyAlone
    case needsColorKey(Int)
    case unsupported

    public var isError: Bool {
        switch self {
        case .saved, .readComplete, .nothingToSave: false
        default: true
        }
    }

    /// How long it stays.
    public var lifetime: Duration {
        if case .untestedFirmware = self { return .seconds(10) }
        if case .readFailedTryOtherFormat = self { return .seconds(10) }
        if isError { return .seconds(6) }
        if case .saved(simulated: true) = self { return .seconds(4) }
        return .seconds(2.5)
    }
}

/// How actions read on key caps and in lists: macOS's modifier symbols, then the key.
public enum ActionText {
    /// "⌃⌥⇧⌘", in the order macOS writes them; a right-hand modifier is marked "R".
    public static func modifiers(_ modifiers: Modifiers) -> String {
        let order: [(Modifiers, Modifiers, String)] = [
            (.control, .rightControl, "⌃"), (.option, .rightOption, "⌥"), (.shift, .rightShift, "⇧"),
            (.command, .rightCommand, "⌘"),
        ]
        return order.map { left, right, symbol in
            (modifiers.contains(left) ? symbol : "") + (modifiers.contains(right) ? "R" + symbol : "")
        }
        .joined()
    }

    /// "⌘C", or "⌃⇧" for modifiers alone.
    public static func stroke(_ stroke: KeyStroke) -> String {
        modifiers(stroke.modifiers) + (stroke.isModifiersOnly ? "" : key(stroke.key))
    }

    /// The presses one after another.
    public static func keys(_ macro: KeyMacro) -> String {
        macro.strokes.map(stroke).joined(separator: " ")
    }

    /// A key's label, or its usage in hex when the app has no name for it.
    public static func key(_ usage: UInt8) -> String {
        KeyUsage.named(usage)?.label ?? String(format: "0x%02X", usage)
    }
}
