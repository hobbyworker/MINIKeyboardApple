import Domain

// Settings ▸ Keyboards and the communication line of Keyboard Information: each keyboard's options. A simulated
// keyboard is listed apart from a real one of the same model, with options of its own that are never saved.
extension KeyboardEditorViewModel {
    /// The keyboards connected before, and the one connected now, each with its options — keyboards nothing applies to
    /// left out.
    public var keyboardSettings: [KeyboardSettings] {
        var entries = knownModels.map { OptionsTarget(model: $0, isSimulated: false) }
        if let current = currentTarget, current.model.hasOptions, !entries.contains(current) { entries.append(current) }
        return entries.sorted().map { target in
            KeyboardSettings(model: target.model, options: options(target), isSimulated: target.isSimulated,
                             connected: target == currentTarget ? identification : nil)
        }
    }

    /// Whether the way of talking to the connected keyboard can change now — not while the app identifies, reads or
    /// saves it.
    public var canChangeCommunication: Bool { activity == nil }

    /// Talks to the keyboard `id` (`KeyboardSettings.id`) as `choice` says. The connected keyboard is read again at
    /// once — after asking, when that would drop changes not saved.
    public func setCommunication(_ choice: CommunicationChoice, for id: String) async {
        guard let target = target(id), case .identified = target.model else { return }
        guard options(target).recordFormat != choice.recordFormat else { return }
        if target == currentTarget {
            guard canChangeCommunication else { return }
            await request(.communication(choice))
        } else {
            var options = options(target)
            options.recordFormat = choice.recordFormat
            setOptions(options, target)
        }
    }

    /// The communication of the connected keyboard, from Keyboard Information.
    public func setCommunication(_ choice: CommunicationChoice) async {
        guard let current = currentTarget else { return }
        await setCommunication(choice, for: current.id)
    }

    /// Turns the 1189:8890's lighting workaround on or off for the keyboard `id`.
    public func setPreventsLightingKeyRepeat(_ isOn: Bool, for id: String) {
        guard let target = target(id), case .k8890 = target.model else { return }
        var options = options(target)
        options.preventsLightingKeyRepeat = isOn
        setOptions(options, target)
    }

    /// Turns one of the 1189:8890's extensions on or off for the keyboard `id` — not one its report ID can't take.
    public func setExtension(_ kind: KeyExtension, _ isOn: Bool, for id: String) {
        guard let target = target(id), case .k8890(_, let reportID) = target.model,
              kind.domain.availability(reportID: reportID) != .unavailable
        else { return }
        var options = options(target)
        options.set(kind.domain, isOn)
        setOptions(options, target)
    }

    // MARK: - Which options

    /// The connected keyboard, once it is identified.
    private var currentTarget: OptionsTarget? {
        currentModel.map { OptionsTarget(model: $0, isSimulated: source.isSimulated) }
    }

    /// The keyboard a settings ID names — a simulated one only while it is connected.
    private func target(_ id: String) -> OptionsTarget? {
        let prefix = KeyboardSettings.simulatorPrefix
        guard id.hasPrefix(prefix) else {
            return KeyboardModel(storageKey: id).map { OptionsTarget(model: $0, isSimulated: false) }
        }
        let target = KeyboardModel(storageKey: String(id.dropFirst(prefix.count))).map {
            OptionsTarget(model: $0, isSimulated: true)
        }
        return target == currentTarget ? target : nil
    }

    private func options(_ target: OptionsTarget) -> KeyboardOptions {
        target.isSimulated ? simulatorOptions[target.model] ?? .defaults(for: target.model) : options(for: target.model)
    }

    private func setOptions(_ options: KeyboardOptions, _ target: OptionsTarget) {
        if target == currentTarget {
            setCurrentOptions(options)
        } else if !target.isSimulated {
            setOptions(options, for: target.model)
        }
    }
}

/// A keyboard whose options Settings shows: a real one, or the simulated one connected.
struct OptionsTarget: Hashable, Comparable {
    let model: KeyboardModel
    let isSimulated: Bool

    var id: String {
        isSimulated ? KeyboardSettings.simulatorPrefix + model.storageKey : model.storageKey
    }

    static func < (a: Self, b: Self) -> Bool {
        a.model == b.model ? !a.isSimulated && b.isSimulated : a.model < b.model
    }
}

/// A simulated keyboard's options as the identification reads them: what was set for it, or what it starts with.
struct SimulatorOptions: KeyboardOptionsRepository {
    let kept: [KeyboardModel: KeyboardOptions]

    func options(for model: KeyboardModel) -> KeyboardOptions { kept[model] ?? .defaults(for: model) }
    func save(_ options: KeyboardOptions, for model: KeyboardModel) {}
    func knownModels() -> [KeyboardModel] { [] }
    func remember(_ model: KeyboardModel) {}
}
