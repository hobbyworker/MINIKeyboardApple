import Foundation
import Observation
import Domain

/// The main window's state and what the user does in it: the keyboard connected, its layout, the layer, key
/// and page shown, and the app's copy of the keyboard's configuration. The rules are the use cases'; this
/// keeps the screen, turns their outcomes into notices, and gives the views what they draw in the
/// presentation's own types (`KeyboardEditorViewModel+Screen`).
@MainActor
@Observable
public final class KeyboardEditorViewModel {
    public private(set) var activity: Activity?
    public private(set) var notice: Notice?
    /// How many saves a keyboard on USB took while the app ran — not the simulator's, and not one that read back
    /// differently or couldn't be checked: what a build may count.
    public private(set) var keyboardSaves = 0
    /// The simulator's saves count too — for trying what a build says after a few saves without a keyboard. The app turns
    /// it on in a debug build started with `-CountSimulatorSaves YES` only.
    @ObservationIgnored public var countsSimulatorSaves = false
    /// A switch to another keyboard the user asked for, waiting for them to agree that the changes not saved go.
    public private(set) var pendingSwitch: KeyboardSwitch?
    /// The layout sheet is up — on its own when a keyboard that can't say its shape needs one set.
    public var isChoosingLayout = false
    public var tab: EditorTab = .keys
    public var layer = 0
    /// Keys typed on the Mac's keyboard go to the selected key, as the Keys page's keys do.
    public var isTypingKeys = false {
        didSet {
            typedModifiers = []
            typedKeyWhileHeld = false
        }
    }

    private(set) var connection: ConnectionState = .searching
    private(set) var identification: KeyboardIdentification?
    private(set) var resolvedLayout: ResolvedLayout?
    /// Set here and in the extensions that edit it.
    var configuration = KeyboardConfiguration(layerCount: 3)
    var selection: ControlID?
    /// Modifiers picked for the next key.
    var held: Modifiers = []
    /// The keyboard on USB, or a simulated one.
    private(set) var source: KeyboardSource = .hardware
    /// The keyboards on USB and the one open.
    private(set) var attached: AttachedKeyboards = .none
    /// Controls chosen together by dragging a rectangle over them — dragging one of them moves them all. Set in the
    /// arranging extension.
    var group: Set<ControlID> = []
    /// A rectangle being dragged, or controls being moved.
    var drag: CanvasDrag?
    /// The keyboards connected before, whose options Settings lists.
    private(set) var knownModels: [KeyboardModel] = []
    /// Each keyboard's options as last read or set.
    private(set) var modelOptions: [KeyboardModel: KeyboardOptions] = [:]
    /// What was set for simulated keyboards — kept while the app runs, never saved.
    private(set) var simulatorOptions: [KeyboardModel: KeyboardOptions] = [:]

    @ObservationIgnored private let observeConnection: ObserveConnectionUseCase
    @ObservationIgnored private let retryConnectionUseCase: RetryConnectionUseCase
    @ObservationIgnored private let identifyKeyboard: IdentifyKeyboardUseCase
    @ObservationIgnored private let resolveLayout: ResolveLayoutUseCase
    @ObservationIgnored private let chooseLayoutUseCase: ChooseLayoutUseCase
    @ObservationIgnored private let readKeyboard: ReadKeyboardUseCase
    @ObservationIgnored private let saveKeyboard: SaveKeyboardUseCase
    @ObservationIgnored private let keyboardSource: KeyboardSourceUseCase?
    @ObservationIgnored private let observeAttachedKeyboards: ObserveAttachedKeyboardsUseCase?
    @ObservationIgnored private let selectKeyboardUseCase: SelectKeyboardUseCase?
    @ObservationIgnored private let keyboardOptions: KeyboardOptionsUseCase?
    @ObservationIgnored let rearrange = RearrangeUseCase()
    /// The modifiers held on the Mac's keyboard while typing keys, at most — and whether a key went down with them.
    @ObservationIgnored var typedModifiers: Modifiers = []
    @ObservationIgnored var typedKeyWhileHeld = false
    @ObservationIgnored let appendStroke = AppendStrokeUseCase()
    @ObservationIgnored private let removeLastStrokeUseCase = RemoveLastStrokeUseCase()
    @ObservationIgnored private let setAction = SetActionUseCase()
    @ObservationIgnored private let setPressDelay = SetPressDelayUseCase()
    @ObservationIgnored private let setKeyDelayUseCase = SetKeyDelayUseCase()
    @ObservationIgnored private let clear = ClearUseCase()
    @ObservationIgnored private let setLighting = SetLightingUseCase()
    @ObservationIgnored private var connectionTask: Task<Void, Never>?
    @ObservationIgnored private var attachedTask: Task<Void, Never>?
    @ObservationIgnored private var noticeTask: Task<Void, Never>?
    /// Goes up whenever the connection changes to another keyboard, or to none. Identifying, reading and saving note
    /// it as they start, so what they bring back from one keyboard is never taken for the next's — two keyboards of
    /// one USB ID look the same.
    @ObservationIgnored private var connectionSerial = 0

    public init(
        observeConnection: ObserveConnectionUseCase, retryConnection: RetryConnectionUseCase,
        identifyKeyboard: IdentifyKeyboardUseCase, resolveLayout: ResolveLayoutUseCase,
        chooseLayout: ChooseLayoutUseCase, readKeyboard: ReadKeyboardUseCase, saveKeyboard: SaveKeyboardUseCase,
        keyboardSource: KeyboardSourceUseCase? = nil, observeAttachedKeyboards: ObserveAttachedKeyboardsUseCase? = nil,
        selectKeyboard: SelectKeyboardUseCase? = nil, keyboardOptions: KeyboardOptionsUseCase? = nil
    ) {
        self.observeConnection = observeConnection
        retryConnectionUseCase = retryConnection
        self.identifyKeyboard = identifyKeyboard
        self.resolveLayout = resolveLayout
        chooseLayoutUseCase = chooseLayout
        self.readKeyboard = readKeyboard
        self.saveKeyboard = saveKeyboard
        self.keyboardSource = keyboardSource
        self.observeAttachedKeyboards = observeAttachedKeyboards
        selectKeyboardUseCase = selectKeyboard
        self.keyboardOptions = keyboardOptions
        knownModels = keyboardOptions?.knownModels() ?? []
    }

    /// Follows the keyboard, and the keyboards plugged in; one that comes is identified at once.
    public func start() {
        guard connectionTask == nil else { return }
        if let observeAttachedKeyboards {
            attachedTask = Task { [weak self] in
                for await keyboards in await observeAttachedKeyboards.execute() {
                    self?.attached = keyboards
                }
            }
        }
        let observeConnection = observeConnection
        let keyboardSource = keyboardSource
        connectionTask = Task { [weak self] in
            if let keyboardSource {
                let source = await keyboardSource.current()
                self?.source = source
            }
            for await state in await observeConnection.execute() {
                guard let self else { return }
                self.connectionChanged(state)
            }
        }
    }

    // MARK: - State the rules work on

    var keyboard: ConnectedKeyboard? { connection.keyboard }

    var capabilities: KeyboardCapabilities? {
        identification.map { KeyboardCapabilities(commands: $0.commands, options: currentOptions) }
    }

    /// Which keyboard is connected, as its options know it — once it is identified.
    var currentModel: KeyboardModel? {
        guard let keyboard, let identification else { return nil }
        return KeyboardModel(usb: keyboard.usb, identification: identification)
    }

    /// The connected keyboard's options — a simulated keyboard's own (`simulatorOptions`).
    var currentOptions: KeyboardOptions? {
        currentModel.map { source.isSimulated ? simulatorOptions[$0] ?? .defaults(for: $0) : options(for: $0) }
    }

    /// The options kept for `model`, or what it starts with.
    func options(for model: KeyboardModel) -> KeyboardOptions {
        modelOptions[model] ?? keyboardOptions?.options(for: model) ?? .defaults(for: model)
    }

    /// Whether a lighting save to the connected 1189:8890 ends with the save that stops its key repeat — read at every
    /// write, so a change in Settings applies at once.
    public var preventsLightingKeyRepeat: Bool {
        currentOptions?.preventsLightingKeyRepeat ?? true
    }

    /// Connected, identified and not busy.
    public var isReady: Bool { keyboard != nil && identification != nil && activity == nil }

    public var layerCount: Int { capabilities?.layerCount ?? 3 }

    public var availableTabs: [EditorTab] {
        guard let capabilities else { return EditorTab.allCases }
        return EditorTab.allCases.filter { $0 != .delay || capabilities.delays != .unavailable }
    }

    /// Whether the keyboard reads back at all — then the header has Read.
    public var readsBack: Bool { (capabilities?.reading ?? .never) != .never }

    public var canRead: Bool { isReady && readsBack }

    public var hasUnsavedChanges: Bool { configuration.hasUnsavedChanges }

    func action(for control: ControlID) -> KeyAction? {
        configuration.action(control, layer: layer)
    }

    var selectedAction: KeyAction? { selection.flatMap(action) }

    var lighting: LayerLighting? { configuration.lighting(layer: layer) }

    /// The colour of a key on a keyboard that lights each key.
    func keyColor(for control: ControlID) -> KeyColor? {
        guard case .perKeyColor(_, let keys)? = capabilities?.lighting, case .perKey(_, let colors)? = lighting,
              let index = SetLightingUseCase.colorIndex(of: control, keys: keys)
        else { return nil }
        return colors[index]
    }

    // MARK: - Connection

    /// Takes each state as it comes, even while work with the keyboard is under way — the work sees the change when
    /// it ends. A keyboard that comes is identified on its own, without holding up the states after it.
    private func connectionChanged(_ state: ConnectionState) {
        let previous = connection.keyboard
        connection = state
        guard state.keyboard != previous else { return }
        connectionSerial += 1
        identification = nil
        selection = nil
        group = []
        drag = nil
        held = []
        isTypingKeys = false
        // A sheet for the keyboard that went goes with it; the next one asks again if it needs to. So does a
        // question about leaving it.
        isChoosingLayout = false
        pendingSwitch = nil
        if let keyboard = state.keyboard {
            if keyboard.usb != previous?.usb { resolvedLayout = nil }
            Task { [weak self] in await self?.identify() }
        }
    }

    public func retryConnection() async {
        await retryConnectionUseCase.execute()
    }

    /// Settles the keyboard's commands and layout, then reads it if it reads back on its own. A keyboard of a type
    /// the app hasn't been tried on is then said to be one, in place of what the read said.
    public func identify() async {
        guard let keyboard, identification == nil, activity == nil else { return }
        let serial = connectionSerial
        activity = .identifying
        let identified: KeyboardIdentification?
        do {
            identified = try await identifyKeyboard.execute(
                keyboard, options: source.isSimulated ? SimulatorOptions(kept: simulatorOptions) : nil)
        } catch {
            identified = nil
        }
        guard serial == connectionSerial else {
            await keyboardChangedDuringWork()
            return
        }
        activity = nil
        guard let identified else {
            show(.identifyFailed)
            return
        }
        identification = identified
        if let model = currentModel {
            modelOptions[model] = keyboardOptions?.options(for: model)
            if !source.isSimulated, model.hasOptions, !knownModels.contains(model) {
                keyboardOptions?.remember(model)
                knownModels = keyboardOptions?.knownModels() ?? knownModels
            }
        }
        let capabilities = KeyboardCapabilities(commands: identified.commands, options: currentOptions)
        let resolved = resolveLayout.execute(keyboard, identification: identified)
        resolvedLayout = resolved
        configuration = KeyboardConfiguration(layerCount: capabilities.layerCount)
        layer = min(layer, capabilities.layerCount - 1)
        if !availableTabs.contains(tab) { tab = .keys }
        isChoosingLayout = resolved.needsChoice
        var readFailed = false
        if capabilities.reading == .onConnect {
            readFailed = await performRead(announce: false) == false
        }
        // A read that failed in a format that may be wrong says where to change it, in place of this.
        if let identity = identified.identity, !identity.isKnownType, serial == connectionSerial,
           !(readFailed && identified.formatMayBeWrong) {
            show(.untestedFirmware(type: identity.type))
        }
    }

    // MARK: - Reading and saving

    public func read(announce: Bool = true) async {
        await performRead(announce: announce)
    }

    /// Whether the read went through — nil when there was nothing to read or the keyboard changed. A read that came back
    /// short in a format that may be wrong didn't: what did come may be another format's records (a standard keyboard
    /// answers a legacy read with fewer records), so it says where to change the format.
    @discardableResult
    private func performRead(announce: Bool) async -> Bool? {
        guard canRead, let capabilities, let layout = resolvedLayout?.layout else { return nil }
        let serial = connectionSerial
        activity = .reading
        let outcome = await readKeyboard.execute(configuration, capabilities: capabilities, layout: layout)
        guard serial == connectionSerial else {
            await keyboardChangedDuringWork()
            return nil
        }
        activity = nil
        configuration = outcome.configuration
        let formatMayBeWrong = identification?.formatMayBeWrong == true
        if outcome.error != nil || (!outcome.unread.isEmpty && formatMayBeWrong) {
            show(formatMayBeWrong ? .readFailedTryOtherFormat : .readFailed)
            return false
        } else if !outcome.unread.isEmpty {
            show(.readIncomplete)
        } else if announce {
            show(.readComplete)
        }
        return true
    }

    public func save() async {
        guard isReady, let capabilities, let layout = resolvedLayout?.layout else { return }
        guard configuration.hasUnsavedChanges else {
            show(.nothingToSave)
            return
        }
        let serial = connectionSerial
        activity = .saving
        let outcome: Result<SaveKeyboardUseCase.Outcome, KeyboardDeviceError>
        do {
            outcome = .success(try await saveKeyboard.execute(configuration, capabilities: capabilities, layout: layout))
        } catch {
            outcome = .failure(error)
        }
        // Not saved to the keyboard there now; the changes stay marked. The read back after writing is part of the save.
        guard serial == connectionSerial else {
            await keyboardChangedDuringWork()
            return
        }
        activity = nil
        switch outcome {
        case .success(.saved(let saved, let check)):
            configuration = saved
            switch check {
            case .notChecked, .matched:
                show(.saved(simulated: activeSimulatorID != nil))
                if activeSimulatorID == nil || countsSimulatorSaves { keyboardSaves += 1 }
            case .differs: show(.savedButDiffers)
            case .couldNotCheck: show(.savedButUnchecked)
            }
        case .success(.nothingToSave):
            show(.nothingToSave)
        case .failure(.writeFailed(let code)):
            show(.writeFailed(code))
        case .failure(.unsupported):
            show(.unsupported)
        case .failure:
            show(.keyboardGone)
        }
    }

    /// Ends work whose keyboard changed while it was under way. What it brought back is the last keyboard's — or
    /// part of each — so it is dropped, and the keyboard there now, which waited for the work, is identified.
    private func keyboardChangedDuringWork() async {
        activity = nil
        show(.keyboardGone)
        await identify()
    }

    // MARK: - Layout

    /// The layout and rotation the user chose; on a keyboard that said its shape, only the rotation.
    func chooseLayout(_ layout: KeyboardLayout, rotation: Rotation) {
        guard let keyboard, let resolved = resolvedLayout else { return }
        resolvedLayout = chooseLayoutUseCase.execute(resolved, layout: layout, rotation: rotation, for: keyboard.usb)
        isChoosingLayout = false
        if let selection, resolvedLayout?.layout.controls.contains(selection) == false { self.selection = nil }
        if let controls = resolvedLayout?.layout.controls { group.formIntersection(controls) }
        drag = nil
    }

    /// One of the cross-platform app's layouts by its name, or with nil the keyboard's own — only turned.
    public func chooseLayout(_ id: String?, quarterTurns: Int) {
        guard let layout = id.flatMap(KeyboardLayout.named) ?? resolvedLayout?.layout else { return }
        chooseLayout(layout, rotation: Self.rotation(quarterTurns))
    }

    /// An arrangement: keys, keys to a row, knobs.
    public func chooseArrangement(keys: Int, columns: Int, knobs: Int, quarterTurns: Int) {
        guard let shape = GridShape(keys: keys, columns: columns, knobs: knobs) else { return }
        chooseLayout(shape.layout, rotation: Self.rotation(quarterTurns))
    }

    /// Whether there is a layout to turn or change — the connected keyboard's. With none connected the last one is
    /// still drawn, dimmed, but there is nothing to change it on.
    public var hasLayout: Bool { resolvedLayout != nil && keyboard != nil }

    public func rotate() {
        guard let resolved = resolvedLayout else { return }
        chooseLayout(resolved.layout, rotation: resolved.rotation.next)
    }

    static func rotation(_ quarterTurns: Int) -> Rotation {
        Rotation(rawValue: ((quarterTurns % 4) + 4) % 4) ?? .upright
    }

    // MARK: - Editing

    public func select(_ control: ControlRef) {
        guard isReady else { return }
        selection = control.id
        group = []
    }

    private var target: EditTarget? {
        capabilities.map { EditTarget(capabilities: $0, layer: layer, control: selection) }
    }

    func edit(_ change: (inout KeyboardConfiguration, EditTarget) -> EditOutcome) {
        guard isReady, let target else { return }
        report(change(&configuration, target))
    }

    /// A key, with the modifiers held for it.
    public func press(_ key: KeyUsage) {
        let stroke = KeyStroke(modifiers: held, key: key.usage)
        edit { appendStroke.execute(stroke, in: &$0, at: $1) }
        held = []
    }

    /// A shifted symbol: Shift and its key.
    public func press(shifted key: KeyUsage) {
        let stroke = KeyStroke(modifiers: held.union(.shift), key: key.usage)
        edit { appendStroke.execute(stroke, in: &$0, at: $1) }
        held = []
    }

    public func toggle(_ modifier: ModifierKey) {
        held.formSymmetricDifference(modifier.modifiers)
    }

    /// The held modifiers alone, which makes the key a modifier key.
    public func assignHeldModifiers() {
        guard !held.isEmpty else { return }
        let stroke = KeyStroke(modifiers: held, key: 0)
        edit { appendStroke.execute(stroke, in: &$0, at: $1) }
        held = []
    }

    public func removeLastStroke() {
        edit { removeLastStrokeUseCase.execute(in: &$0, at: $1) }
    }

    public func assign(_ media: MediaChoice) {
        edit { setAction.execute(.media(media.key), in: &$0, at: $1) }
    }

    public func assign(_ mouse: MouseChoice) {
        edit { setAction.execute(.mouse(mouse.action), in: &$0, at: $1) }
    }

    public func setDelay(press index: Int, milliseconds: Int) {
        edit { setPressDelay.execute(press: index, milliseconds: milliseconds, in: &$0, at: $1) }
    }

    public func setKeyDelay(milliseconds: Int) {
        edit { setKeyDelayUseCase.execute(milliseconds: milliseconds, in: &$0, at: $1) }
    }

    /// The selected key — or the keys chosen together.
    public func clearSelected() {
        guard group.isEmpty else {
            guard isReady, let capabilities else { return }
            for control in group.sorted() {
                report(clear.execute(in: &configuration, at: EditTarget(capabilities: capabilities, layer: layer, control: control)))
            }
            return
        }
        edit { clear.execute(in: &$0, at: $1) }
    }

    public func clearLayer() {
        guard let layout = resolvedLayout?.layout else { return }
        let layer = layer
        edit { configuration, _ in clear.executeAll(layout, in: &configuration, layer: layer) }
    }

    public func setLightingMode(_ mode: Int) {
        edit { setLighting.execute(mode: UInt8(clamping: mode), in: &$0, at: $1) }
    }

    public func setLightColor(_ color: LEDColor) {
        edit { setLighting.execute(color: color.color, in: &$0, at: $1) }
    }

    public func setKeyColor(_ color: RGB) {
        edit { setLighting.execute(keyColor: color.keyColor, in: &$0, at: $1) }
    }

    func report(_ outcome: EditOutcome) {
        switch outcome {
        case .applied: break
        case .needsSelection: show(.selectControlFirst)
        case .unsupported: show(.unsupported)
        case .full(let limit): show(.full(limit))
        case .modifiersOnlyAlone: show(.modifiersOnlyAlone)
        case .needsColorKey(let keys): show(.needsColorKey(keys))
        }
    }

    // MARK: - Simulator

    public var canSelectSource: Bool { keyboardSource != nil }

    /// Every keyboard the simulator plays, when it is wired in.
    public var simulatorChoices: [SimulatorChoice] {
        keyboardSource == nil ? [] : SimulatedModel.all.map(SimulatorChoice.init)
    }

    /// The simulated keyboard in use, or nil for the keyboard on USB.
    public var activeSimulatorID: String? {
        if case .simulated(let model) = source { return model.id }
        return nil
    }

    /// Whether the app can go to another keyboard now — not while it identifies, reads or saves this one: the work
    /// would end on the next.
    public var canSwitchKeyboard: Bool { activity == nil }

    /// Opens another of the keyboards plugged in. The switch reports "searching" first, as after re-plugging. With
    /// changes not saved to the keyboard open, it waits for the user to agree (`pendingSwitch`).
    public func selectKeyboard(_ id: String) async {
        guard canSwitchKeyboard, id != attached.selected, attached.keyboards.contains(where: { $0.id == id })
        else { return }
        await request(.keyboard(id))
    }

    /// Switches to a simulated keyboard, or with nil to the keyboard on USB. The switch reports "searching"
    /// first, so the window starts over as after re-plugging. With changes not saved to the keyboard open, it waits
    /// for the user to agree (`pendingSwitch`).
    public func selectSimulator(_ id: String?) async {
        guard canSwitchKeyboard, keyboardSource != nil, let new = Self.source(simulator: id), new != source
        else { return }
        await request(.simulator(id))
    }

    /// Makes the switch waiting for an answer; the changes not saved go with the keyboard.
    public func confirmSwitch() async {
        guard let pending = pendingSwitch else { return }
        pendingSwitch = nil
        guard canSwitchKeyboard else { return }
        await perform(pending)
    }

    /// Forgets the switch waiting for an answer: the keyboard and its changes stay.
    public func cancelSwitch() {
        pendingSwitch = nil
    }

    /// Asks first only when the changes could still be saved: once their keyboard has gone, or none opened, they
    /// can't be, and the switch is made at once.
    func request(_ change: KeyboardSwitch) async {
        if hasUnsavedChanges, keyboard != nil, identification != nil {
            pendingSwitch = change
        } else {
            await perform(change)
        }
    }

    private func perform(_ change: KeyboardSwitch) async {
        switch change {
        case .keyboard(let id):
            await selectKeyboardUseCase?.execute(id)
        case .simulator(let id):
            guard let keyboardSource, let new = Self.source(simulator: id), new != source else { return }
            await keyboardSource.select(new)
            source = new
        case .communication(let choice):
            await applyCommunication(choice)
        }
    }

    /// Talks to the connected keyboard as `choice` says from now on: identifies it again, which settles the format,
    /// and reads it in that.
    private func applyCommunication(_ choice: CommunicationChoice) async {
        guard let model = currentModel, case .identified = model, activity == nil, var options = currentOptions else { return }
        options.recordFormat = choice.recordFormat
        setCurrentOptions(options)
        identification = nil
        selection = nil
        group = []
        drag = nil
        await identify()
    }

    /// Keeps `options` for `model`; the connected keyboard's capabilities follow at once.
    func setOptions(_ options: KeyboardOptions, for model: KeyboardModel) {
        keyboardOptions?.save(options, for: model)
        modelOptions[model] = keyboardOptions?.options(for: model) ?? options
    }

    /// Keeps `options` for the connected keyboard — for a simulated one, only while the app runs and apart from a
    /// real keyboard's, so trying a setting on the simulator changes no keyboard's.
    func setCurrentOptions(_ options: KeyboardOptions) {
        guard let model = currentModel else { return }
        if source.isSimulated {
            simulatorOptions[model] = options
        } else {
            setOptions(options, for: model)
        }
    }

    /// A simulated keyboard by its choice's ID, or with nil the keyboard on USB.
    private static func source(simulator id: String?) -> KeyboardSource? {
        guard let id else { return .hardware }
        return SimulatedModel.all.first { $0.id == id }.map(KeyboardSource.simulated)
    }

    // MARK: - Notices

    public func dismissNotice() {
        noticeTask?.cancel()
        notice = nil
    }

    func show(_ notice: Notice) {
        self.notice = notice
        noticeTask?.cancel()
        noticeTask = Task { [weak self] in
            try? await Task.sleep(for: notice.lifetime)
            guard !Task.isCancelled else { return }
            self?.notice = nil
        }
    }
}

/// The device log window.
@MainActor
@Observable
public final class DeviceLogViewModel {
    public struct Line: Hashable, Sendable, Identifiable {
        public enum Direction: Hashable, Sendable { case output, input, event }

        /// What happened to the connection; the window names it.
        public enum Event: Hashable, Sendable {
            case searching
            case connected(usb: String, interface: Int)
            case needsPermission
            case openFailed(code: Int32)
            case writeFailed(code: Int32)
            case simulated(id: String)
        }

        public let id: UUID
        public let date: Date
        public let direction: Direction
        /// Every byte of the report written or read; empty for an event.
        public let bytes: [UInt8]
        public let event: Event?

        /// The report up to the zero padding at its end: "03 FB FB FB".
        public var summary: String { PacketText.summary(bytes) }

        /// Whether `summary` leaves bytes out.
        public var isShortened: Bool { PacketText.summaryCount(bytes) < bytes.count }

        /// Every byte, 16 to a row after the row's offset: "0010  00 00 00 …".
        public var rows: [String] { PacketText.rows(bytes) }

        /// Every byte on one line.
        public var hex: String { PacketText.hex(bytes[...]) }
    }

    public private(set) var entries: [Line] = []

    @ObservationIgnored private let log: DeviceLogUseCase
    @ObservationIgnored private var observation: Task<Void, Never>?

    public init(log: DeviceLogUseCase) {
        self.log = log
    }

    public func start() {
        guard observation == nil else { return }
        let log = log
        observation = Task { [weak self] in
            for await entries in await log.entries() {
                guard let self else { return }
                self.entries = entries.map(Self.line)
            }
        }
    }

    public func clear() {
        let log = log
        Task { await log.clear() }
    }

    private static func line(_ entry: DeviceLogEntry) -> Line {
        switch entry.content {
        case .output(let bytes):
            return Line(id: entry.id, date: entry.date, direction: .output, bytes: bytes, event: nil)
        case .input(let bytes):
            return Line(id: entry.id, date: entry.date, direction: .input, bytes: bytes, event: nil)
        case .event(let event):
            let shown: Line.Event = switch event {
            case .searching: .searching
            case .connected(let usb, let interface): .connected(usb: usb.description, interface: interface)
            case .needsPermission: .needsPermission
            case .openFailed(let code): .openFailed(code: code)
            case .writeFailed(let code): .writeFailed(code: code)
            case .simulated(let id): .simulated(id: id)
            }
            return Line(id: entry.id, date: entry.date, direction: .event, bytes: [], event: shown)
        }
    }
}
