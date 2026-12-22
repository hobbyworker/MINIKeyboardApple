import Foundation
import Domain

/// Each keyboard's options in the user defaults under "KeyboardOptions.<model>" (`KeyboardModel.storageKey`) — only
/// what the user set; the rest is what the keyboard starts with — and the keyboards connected before under
/// "KnownKeyboards". Before 1.3.0 the 8890's workaround was one setting for every keyboard, "PreventLightingKeyRepeat":
/// a keyboard that has no value of its own starts from it.
/// `@unchecked Sendable`: `UserDefaults` is thread-safe and this type holds nothing else.
public final class UserDefaultsKeyboardOptions: KeyboardOptionsRepository, @unchecked Sendable {
    /// The one setting before 1.3.0.
    public static let legacyLightingKeyRepeatKey = "PreventLightingKeyRepeat"
    static let knownKey = "KnownKeyboards"

    private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    /// What is kept: a value for each option set, none for the others.
    private struct Stored: Codable {
        var recordFormat: String?
        var preventsLightingKeyRepeat: Bool?
        var functionKeys: Bool?
        var mediaKeys: Bool?
    }

    /// What a keyboard starts with, before anything set for it.
    private func baseline(for model: KeyboardModel) -> KeyboardOptions {
        var options = KeyboardOptions.defaults(for: model)
        if let legacy = defaults.object(forKey: Self.legacyLightingKeyRepeatKey) as? Bool {
            options.preventsLightingKeyRepeat = legacy
        }
        return options
    }

    public func options(for model: KeyboardModel) -> KeyboardOptions {
        var options = baseline(for: model)
        guard let stored = stored(for: model) else { return options }
        if let format = stored.recordFormat.flatMap(RecordFormatChoice.init(rawValue:)) { options.recordFormat = format }
        if let value = stored.preventsLightingKeyRepeat { options.preventsLightingKeyRepeat = value }
        if let value = stored.functionKeys { options.functionKeys = value }
        if let value = stored.mediaKeys { options.mediaKeys = value }
        return options
    }

    /// Keeps what differs from what the keyboard would start with, and what was kept before — so a default that
    /// changes in a later version changes for those who never set it.
    public func save(_ options: KeyboardOptions, for model: KeyboardModel) {
        let start = baseline(for: model)
        var stored = stored(for: model) ?? Stored()
        if options.recordFormat != start.recordFormat || stored.recordFormat != nil {
            stored.recordFormat = options.recordFormat.rawValue
        }
        if options.preventsLightingKeyRepeat != start.preventsLightingKeyRepeat || stored.preventsLightingKeyRepeat != nil {
            stored.preventsLightingKeyRepeat = options.preventsLightingKeyRepeat
        }
        if options.functionKeys != start.functionKeys || stored.functionKeys != nil {
            stored.functionKeys = options.functionKeys
        }
        if options.mediaKeys != start.mediaKeys || stored.mediaKeys != nil {
            stored.mediaKeys = options.mediaKeys
        }
        guard let data = try? JSONEncoder().encode(stored) else { return }
        defaults.set(data, forKey: Self.key(model))
    }

    public func knownModels() -> [KeyboardModel] {
        (defaults.stringArray(forKey: Self.knownKey) ?? []).compactMap(KeyboardModel.init(storageKey:))
    }

    public func remember(_ model: KeyboardModel) {
        var known = defaults.stringArray(forKey: Self.knownKey) ?? []
        guard !known.contains(model.storageKey) else { return }
        known.append(model.storageKey)
        defaults.set(known, forKey: Self.knownKey)
    }

    private func stored(for model: KeyboardModel) -> Stored? {
        guard let data = defaults.data(forKey: Self.key(model)) else { return nil }
        return try? JSONDecoder().decode(Stored.self, from: data)
    }

    private static func key(_ model: KeyboardModel) -> String {
        "KeyboardOptions.\(model.storageKey)"
    }
}
