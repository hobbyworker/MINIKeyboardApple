import Testing
@testable import Domain

struct EditingTests {
    static let key1 = ControlID.key(number: 1)

    static func target(_ commands: CommandSet, control: ControlID? = key1, layer: Int = 0) -> EditTarget {
        EditTarget(capabilities: KeyboardCapabilities(commands: commands), layer: layer, control: control)
    }

    @Test func pressesAddUp() {
        var configuration = KeyboardConfiguration(layerCount: 3)
        let target = Self.target(.records(.standard))
        #expect(AppendStrokeUseCase().execute(KeyStroke(modifiers: .command, key: 0x06), in: &configuration, at: target) == .applied)
        #expect(AppendStrokeUseCase().execute(KeyStroke(key: 0x28), in: &configuration, at: target) == .applied)
        #expect(configuration.action(Self.key1, layer: 0)
            == .keys(KeyMacro([KeyStroke(modifiers: .command, key: 0x06), KeyStroke(key: 0x28)])))
        #expect(configuration.isChanged(Self.key1, layer: 0))
        #expect(configuration.action(Self.key1, layer: 1) == nil)
    }

    @Test func nothingWithoutASelection() {
        var configuration = KeyboardConfiguration(layerCount: 3)
        let target = Self.target(.records(.standard), control: nil)
        #expect(AppendStrokeUseCase().execute(KeyStroke(key: 0x04), in: &configuration, at: target) == .needsSelection)
        #expect(!configuration.hasUnsavedChanges)
    }

    /// Modifiers alone make a key a modifier key; a key pressed next takes them, as the vendor tools'
    /// modifier buttons work.
    @Test func modifiersAlone() {
        var configuration = KeyboardConfiguration(layerCount: 3)
        let target = Self.target(.packets(reportID: 3))
        #expect(AppendStrokeUseCase().execute(KeyStroke(modifiers: .control, key: 0), in: &configuration, at: target) == .applied)
        #expect(configuration.action(Self.key1, layer: 0) == .keys(KeyMacro([KeyStroke(modifiers: .control, key: 0)])))
        #expect(AppendStrokeUseCase().execute(KeyStroke(modifiers: .shift, key: 0x06), in: &configuration, at: target) == .applied)
        #expect(configuration.action(Self.key1, layer: 0) == .keys(KeyMacro([KeyStroke(modifiers: [.control, .shift], key: 0x06)])))
        #expect(AppendStrokeUseCase().execute(KeyStroke(modifiers: .option, key: 0), in: &configuration, at: target) == .modifiersOnlyAlone)
    }

    /// A key the keyboard's vendor tool doesn't offer isn't added, pressed or set as a whole action.
    @Test func aKeyTheKeyboardIsNotGivenStaysOut() {
        var configuration = KeyboardConfiguration(layerCount: 3)
        let k8890 = Self.target(.packets(reportID: 3))
        #expect(AppendStrokeUseCase().execute(KeyStroke(key: 0x68), in: &configuration, at: k8890) == .unsupported)
        #expect(SetActionUseCase().execute(.keys(KeyMacro([KeyStroke(key: 0x58)])), in: &configuration, at: k8890) == .unsupported)
        #expect(!configuration.hasUnsavedChanges)
        #expect(AppendStrokeUseCase().execute(KeyStroke(key: 0x68), in: &configuration, at: Self.target(.records(.standard))) == .applied)
    }

    @Test func aFullKeyTakesNoMore() {
        var configuration = KeyboardConfiguration(layerCount: 3)
        let target = Self.target(.packets(reportID: 3))
        for _ in 0..<5 {
            #expect(AppendStrokeUseCase().execute(KeyStroke(key: 0x04), in: &configuration, at: target) == .applied)
        }
        #expect(AppendStrokeUseCase().execute(KeyStroke(key: 0x04), in: &configuration, at: target) == .full(5))
    }

    @Test func aMediaKeyReplacesPresses() {
        var configuration = KeyboardConfiguration(layerCount: 3)
        let target = Self.target(.packets(reportID: 3))
        _ = AppendStrokeUseCase().execute(KeyStroke(key: 0x04), in: &configuration, at: target)
        #expect(SetActionUseCase().execute(.media(.mute), in: &configuration, at: target) == .applied)
        #expect(configuration.action(Self.key1, layer: 0) == .media(.mute))
        // The 8890 knows six media keys.
        #expect(SetActionUseCase().execute(.media(.calculator), in: &configuration, at: target) == .unsupported)
        // A key pressed now starts over.
        _ = AppendStrokeUseCase().execute(KeyStroke(key: 0x05), in: &configuration, at: target)
        #expect(configuration.action(Self.key1, layer: 0) == .keys(KeyMacro([KeyStroke(key: 0x05)])))
    }

    @Test func removingPresses() {
        var configuration = KeyboardConfiguration(layerCount: 3)
        let target = Self.target(.records(.legacy))
        _ = AppendStrokeUseCase().execute(KeyStroke(key: 0x04), in: &configuration, at: target)
        _ = AppendStrokeUseCase().execute(KeyStroke(key: 0x05), in: &configuration, at: target)
        #expect(RemoveLastStrokeUseCase().execute(in: &configuration, at: target) == .applied)
        #expect(configuration.action(Self.key1, layer: 0) == .keys(KeyMacro([KeyStroke(key: 0x04)])))
        #expect(RemoveLastStrokeUseCase().execute(in: &configuration, at: target) == .applied)
        #expect(configuration.action(Self.key1, layer: 0) == .unassigned)
        #expect(RemoveLastStrokeUseCase().execute(in: &configuration, at: target) == .unsupported)
    }

    @Test func delays() {
        var configuration = KeyboardConfiguration(layerCount: 3)
        let standard = Self.target(.records(.standard))
        _ = AppendStrokeUseCase().execute(KeyStroke(key: 0x04), in: &configuration, at: standard)
        _ = AppendStrokeUseCase().execute(KeyStroke(key: 0x05), in: &configuration, at: standard)
        #expect(SetPressDelayUseCase().execute(press: 1, milliseconds: 70000, in: &configuration, at: standard) == .applied)
        #expect(configuration.action(Self.key1, layer: 0)
            == .keys(KeyMacro([KeyStroke(key: 0x04), KeyStroke(key: 0x05, delay: 60000)])))
        #expect(SetKeyDelayUseCase().execute(milliseconds: 100, in: &configuration, at: standard) == .unsupported)

        let legacy = Self.target(.records(.legacy))
        #expect(SetKeyDelayUseCase().execute(milliseconds: 9000, in: &configuration, at: legacy) == .applied)
        if case .keys(let macro)? = configuration.action(Self.key1, layer: 0) {
            #expect(macro.delay == 6000)
        } else {
            Issue.record("the key lost its presses")
        }
        #expect(SetPressDelayUseCase().execute(press: 0, milliseconds: 5, in: &configuration, at: Self.target(.packets(reportID: 3))) == .unsupported)
    }

    @Test func clearing() throws {
        var configuration = KeyboardConfiguration(layerCount: 3)
        let target = Self.target(.records(.standard))
        #expect(ClearUseCase().execute(in: &configuration, at: target) == .applied)
        #expect(configuration.action(Self.key1, layer: 0) == .unassigned)
        let layout = try #require(KeyboardLayout.named("6add1"))
        _ = ClearUseCase().executeAll(layout, in: &configuration, layer: 2)
        #expect(layout.controls.allSatisfy { configuration.action($0, layer: 2) == .unassigned })
        #expect(configuration.action(.knob(number: 1, part: .press), layer: 2) == .unassigned)
        configuration.markSaved()
        #expect(!configuration.hasUnsavedChanges)
    }

    @Test func lighting() throws {
        var configuration = KeyboardConfiguration(layerCount: 3)
        let k8890 = Self.target(.packets(reportID: 3))
        #expect(SetLightingUseCase().execute(mode: 2, in: &configuration, at: k8890) == .applied)
        #expect(configuration.lighting(layer: 0) == .mode(2))
        #expect(SetLightingUseCase().execute(mode: 3, in: &configuration, at: k8890) == .unsupported)

        let legacy = Self.target(.records(.legacy), layer: 1)
        #expect(SetLightingUseCase().execute(color: .red, in: &configuration, at: legacy) == .applied)
        #expect(SetLightingUseCase().execute(mode: 4, in: &configuration, at: legacy) == .applied)
        #expect(configuration.lighting(layer: 1) == .colorMode(color: .red, mode: 4))

        let color = KeyColor(red: 1, green: 2, blue: 3)
        let standard = Self.target(.records(.standard), control: .key(number: 16), layer: 2)
        #expect(SetLightingUseCase().execute(keyColor: color, in: &configuration, at: standard) == .applied)
        guard case .perKey(let mode, let colors)? = configuration.lighting(layer: 2) else {
            Issue.record("no colours")
            return
        }
        #expect(mode == 0)
        #expect(colors[15] == color)
        let knob = Self.target(.records(.standard), control: .knob(number: 1, part: .press), layer: 2)
        #expect(SetLightingUseCase().execute(keyColor: color, in: &configuration, at: knob) == .needsColorKey(16))
    }

    @Test func readingReplacesWhatTheAppHad() {
        var configuration = KeyboardConfiguration(layerCount: 3)
        configuration.set(.media(.mute), for: Self.key1, layer: 0)
        configuration.applyRead([Self.key1: .mouse(.leftClick)], layer: 0)
        #expect(configuration.action(Self.key1, layer: 0) == .mouse(.leftClick))
        #expect(!configuration.hasUnsavedChanges)
    }
}

/// A keyboard that answers as told, and keeps what is written to it — as `keeps` and `keepsLighting` turn it.
final class FakeDevice: KeyboardDeviceRepository, @unchecked Sendable {
    var identities: [Result<KeyboardIdentity?, KeyboardDeviceError>] = []
    /// What every layer holds under what was written to it.
    var actions: [ControlID: KeyAction] = [:]
    /// Controls whose answers don't come, by layer.
    var unread: [Int: Set<ControlID>] = [:]
    /// Controls in records beyond those a read asks for, on every layer.
    var outside: Set<ControlID> = []
    var lightingResult: LayerLighting = .perKey(mode: 1, colors: KeyColor.defaultKeyColors)
    var failRead: KeyboardDeviceError?
    var failWrite: KeyboardDeviceError?
    var keeps: (KeyAction) -> KeyAction = { $0 }
    var keepsLighting: (LayerLighting) -> LayerLighting = { $0 }
    private(set) var asked = 0
    private(set) var writes: [KeyboardConfiguration] = []
    /// The layers read, in order — actions and lights.
    private(set) var reads: [Int] = []
    private(set) var lightingReads: [Int] = []
    private var written: [Int: [ControlID: KeyAction]] = [:]
    private var writtenLighting: [Int: LayerLighting] = [:]

    func askIdentity() async throws(KeyboardDeviceError) -> KeyboardIdentity? {
        asked += 1
        guard !identities.isEmpty else { return nil }
        return try identities.removeFirst().get()
    }

    func readActions(layer: Int, format: RecordFormat, layout: KeyboardLayout) async throws(KeyboardDeviceError) -> LayerRead {
        reads.append(layer)
        if let failRead { throw failRead }
        let missing = unread[layer] ?? []
        let held = actions.merging(written[layer] ?? [:]) { $1 }.filter { !missing.contains($0.key) && !outside.contains($0.key) }
        return LayerRead(actions: held, unread: missing, outside: outside)
    }

    /// The formats a read is answered in, and the formats asked, in order.
    var answeringFormats: Set<RecordFormat> = [.standard, .legacy]
    /// The records that come where only part of a read is answered.
    var partialAnswers: [RecordFormat: Int] = [:]
    private(set) var probes: [RecordFormat] = []

    func readAnswer(in format: RecordFormat) async throws(KeyboardDeviceError) -> ReadAnswer {
        probes.append(format)
        if let failRead, failRead != .noReply { throw failRead }
        if let records = partialAnswers[format] { return ReadAnswer(records: records, isWhole: false) }
        return answeringFormats.contains(format) ? ReadAnswer(records: 24, isWhole: true) : .nothing
    }

    func storedForm(of action: KeyAction, format: RecordFormat) -> KeyAction? { action }

    func readLighting(layer: Int) async throws(KeyboardDeviceError) -> LayerLighting {
        lightingReads.append(layer)
        if let failRead { throw failRead }
        return writtenLighting[layer] ?? lightingResult
    }

    func write(_ configuration: KeyboardConfiguration, commands: CommandSet, layout: KeyboardLayout) async throws(KeyboardDeviceError) {
        if let failWrite { throw failWrite }
        writes.append(configuration)
        for layer in 0..<configuration.layerCount {
            for control in layout.controls where configuration.isChanged(control, layer: layer) {
                written[layer, default: [:]][control] = configuration.action(control, layer: layer).map(keeps)
            }
            if configuration.layers[layer].lightingChanged, let lighting = configuration.lighting(layer: layer) {
                writtenLighting[layer] = keepsLighting(lighting)
            }
        }
    }
}

struct DeviceUseCaseTests {
    static let k884x = ConnectedKeyboard(
        usb: USBIdentity(vendorID: 0x1189, productID: 0x8840), family: .k884x, interfaceNumber: 0, channel: .hid,
        reportID: 3, reportLength: 65, details: nil)
    static let k8890 = ConnectedKeyboard(
        usb: USBIdentity(vendorID: 0x1189, productID: 0x8890), family: .k8890, interfaceNumber: 1,
        channel: .usb(outEndpoint: 2), reportID: 3, reportLength: 65, details: nil)

    @Test func the8890IsAskedNothing() async throws {
        let device = FakeDevice()
        let identification = try await IdentifyKeyboardUseCase(repository: device).execute(Self.k8890)
        #expect(identification.commands == .packets(reportID: 3))
        #expect(device.asked == 0)
    }

    @Test func a884xKeyboardIsAskedUntilItAnswers() async throws {
        let device = FakeDevice()
        let identity = KeyboardIdentity(keyCount: 6, knobCount: 1, type: 10)
        device.identities = [.failure(.invalidReply), .success(nil), .success(identity)]
        let identification = try await IdentifyKeyboardUseCase(repository: device).execute(Self.k884x)
        #expect(identification == KeyboardIdentification(commands: .records(.standard), identity: identity))
        #expect(device.asked == 3)
    }

    @Test func aKeyboardThatNeverAnswersTakesFERecords() async throws {
        let device = FakeDevice()
        let identification = try await IdentifyKeyboardUseCase(repository: device).execute(Self.k884x)
        #expect(identification == KeyboardIdentification(commands: .records(.unidentified), identity: nil))
        #expect(device.asked == 3)
    }

    // MARK: The record format

    static func identify(
        _ identity: KeyboardIdentity, answering formats: Set<RecordFormat>, partly: [RecordFormat: Int] = [:],
        chosen: RecordFormatChoice = .automatic
    ) async throws -> (KeyboardIdentification, [RecordFormat]) {
        let device = FakeDevice()
        device.identities = [.success(identity)]
        device.answeringFormats = formats
        device.partialAnswers = partly
        let options = FakeOptions()
        var kept = KeyboardOptions.defaults(for: .identified(usb: k884x.usb, identity: identity))
        kept.recordFormat = chosen
        options.save(kept, for: .identified(usb: k884x.usb, identity: identity))
        let identification = try await IdentifyKeyboardUseCase(repository: device, options: options).execute(k884x)
        return (identification, device.probes)
    }

    @Test func aKnownTypeIsTalkedToByItsType() async throws {
        let (identification, probes) = try await Self.identify(
            KeyboardIdentity(keyCount: 6, knobCount: 1, type: 10), answering: [])
        #expect(identification.commands == .records(.standard))
        #expect(identification.settlement == .byType)
        #expect(probes.isEmpty)
    }

    /// The 1189:8840 that answers 77 but reads and writes legacy records.
    @Test func anUntriedTypeIsAskedInTheOtherFormatToo() async throws {
        let (identification, probes) = try await Self.identify(
            KeyboardIdentity(keyCount: 3, knobCount: 1, type: 77), answering: [.legacy])
        #expect(identification.commands == .records(.legacy))
        #expect(identification.settlement == .answered)
        #expect(probes == [.standard, .legacy])
        #expect(!identification.formatMayBeWrong)
    }

    @Test func anUntriedTypeBelowTenIsAskedTheOtherWay() async throws {
        let (identification, probes) = try await Self.identify(
            KeyboardIdentity(keyCount: 3, knobCount: 1, type: 5), answering: [.standard])
        #expect(identification.commands == .records(.standard))
        #expect(probes == [.legacy, .standard])
    }

    /// A standard firmware answers 15 of the 24 records of a legacy read: asked that first, it is asked the other way too.
    @Test func aPartAnswerDoesNotSettleTheFormat() async throws {
        let (identification, probes) = try await Self.identify(
            KeyboardIdentity(keyCount: 3, knobCount: 1, type: 5), answering: [.standard], partly: [.legacy: 15])
        #expect(identification.commands == .records(.standard))
        #expect(identification.settlement == .answered)
        #expect(probes == [.legacy, .standard])
    }

    /// Answered in full, a format is settled without asking the other.
    @Test func aWholeAnswerSettlesTheFormat() async throws {
        let (identification, probes) = try await Self.identify(
            KeyboardIdentity(keyCount: 3, knobCount: 1, type: 5), answering: [.standard, .legacy])
        #expect(identification.commands == .records(.legacy))
        #expect(probes == [.legacy])
    }

    /// Answered in part both ways, the longer answer is taken, and the type's format when they are as long.
    @Test func theLongerOfTwoPartAnswersIsTaken() async throws {
        let identity = KeyboardIdentity(keyCount: 3, knobCount: 1, type: 5)
        let (longer, probes) = try await Self.identify(identity, answering: [], partly: [.legacy: 15, .standard: 18])
        #expect(longer.commands == .records(.standard))
        #expect(longer.settlement == .answered)
        #expect(probes == [.legacy, .standard])
        let (even, _) = try await Self.identify(identity, answering: [], partly: [.legacy: 18, .standard: 18])
        #expect(even.commands == .records(.legacy))
        let (alone, _) = try await Self.identify(identity, answering: [], partly: [.legacy: 18])
        #expect(alone.commands == .records(.legacy))
        #expect(alone.settlement == .answered)
    }

    @Test func anUntriedTypeThatAnswersNeitherKeepsItsTypesFormat() async throws {
        let (identification, probes) = try await Self.identify(
            KeyboardIdentity(keyCount: 3, knobCount: 1, type: 77), answering: [])
        #expect(identification.commands == .records(.standard))
        #expect(identification.settlement == .unanswered)
        #expect(identification.formatMayBeWrong)
        #expect(probes == [.standard, .legacy])
    }

    @Test func theUsersChoiceIsTaken() async throws {
        let (identification, probes) = try await Self.identify(
            KeyboardIdentity(keyCount: 6, knobCount: 1, type: 10), answering: [.standard], chosen: .legacy)
        #expect(identification.commands == .records(.legacy))
        #expect(identification.settlement == .chosen)
        #expect(identification.formatMayBeWrong)
        #expect(probes.isEmpty)
    }

    @Test func aWriteFailureEndsTheAsking() async {
        let device = FakeDevice()
        device.identities = [.failure(.writeFailed(code: 1))]
        await #expect(throws: KeyboardDeviceError.writeFailed(code: 1)) {
            try await IdentifyKeyboardUseCase(repository: device).execute(Self.k884x)
        }
        #expect(device.asked == 1)
    }

    @Test func readingTheStandardFormatReadsLightsToo() async throws {
        let device = FakeDevice()
        device.actions = [.key(number: 1): .media(.mute)]
        let layout = try #require(KeyboardLayout.named("6add1"))
        let outcome = await ReadKeyboardUseCase(repository: device).execute(
            KeyboardConfiguration(layerCount: 3), capabilities: KeyboardCapabilities(commands: .records(.standard)), layout: layout)
        #expect(outcome.error == nil)
        #expect(outcome.configuration.action(.key(number: 1), layer: 2) == .media(.mute))
        #expect(outcome.configuration.lighting(layer: 1) == device.lightingResult)

        let legacy = await ReadKeyboardUseCase(repository: device).execute(
            KeyboardConfiguration(layerCount: 3), capabilities: KeyboardCapabilities(commands: .records(.legacy)), layout: layout)
        #expect(legacy.configuration.lighting(layer: 0) == nil)

        let k8890 = await ReadKeyboardUseCase(repository: device).execute(
            KeyboardConfiguration(layerCount: 3), capabilities: KeyboardCapabilities(commands: .packets(reportID: 3)), layout: layout)
        #expect(k8890.error == .unsupported)
    }

    /// A layer whose answers stop early is applied as far as they came, and the read goes on to the next layers.
    @Test func aShortLayerDoesntStopTheRead() async throws {
        let device = FakeDevice()
        device.actions = [.key(number: 1): .media(.mute), .key(number: 5): .media(.volumeUp)]
        device.unread = [0: [.key(number: 5), .key(number: 6)]]
        let layout = try #require(KeyboardLayout.named("6add1"))
        var configuration = KeyboardConfiguration(layerCount: 3)
        configuration.applyRead([.key(number: 5): .mouse(.leftClick)], layer: 0)
        let outcome = await ReadKeyboardUseCase(repository: device).execute(
            configuration, capabilities: KeyboardCapabilities(commands: .records(.standard)), layout: layout)
        #expect(outcome.error == nil)
        #expect(outcome.unread == [0: [.key(number: 5), .key(number: 6)]])
        #expect(device.reads == [0, 1, 2])
        #expect(device.lightingReads == [0, 1, 2])
        #expect(outcome.configuration.action(.key(number: 1), layer: 0) == .media(.mute))
        #expect(outcome.configuration.action(.key(number: 5), layer: 0) == .mouse(.leftClick))
        #expect(outcome.configuration.action(.key(number: 5), layer: 2) == .media(.volumeUp))

        let whole = await ReadKeyboardUseCase(repository: FakeDevice()).execute(
            configuration, capabilities: KeyboardCapabilities(commands: .records(.legacy)), layout: layout)
        #expect(whole.unread.isEmpty)
    }

    /// A read that fails stops the read; the layers read before it stay.
    @Test func aFailedReadStops() async throws {
        let device = FakeDevice()
        device.failRead = .noReply
        let outcome = await ReadKeyboardUseCase(repository: device).execute(
            KeyboardConfiguration(layerCount: 3), capabilities: KeyboardCapabilities(commands: .records(.standard)),
            layout: try #require(KeyboardLayout.named("6add1")))
        #expect(outcome.error == .noReply)
        #expect(device.reads == [0])
    }

    static func save(
        _ configuration: KeyboardConfiguration, on device: FakeDevice, commands: CommandSet = .records(.standard)
    ) async throws -> SaveKeyboardUseCase.Outcome {
        try await SaveKeyboardUseCase(repository: device).execute(
            configuration, capabilities: KeyboardCapabilities(commands: commands), layout: try #require(KeyboardLayout.named("6add1")))
    }

    @Test func savingMarksTheChangesSaved() async throws {
        let device = FakeDevice()
        var configuration = KeyboardConfiguration(layerCount: 3)
        #expect(try await Self.save(configuration, on: device) == .nothingToSave)
        configuration.set(.media(.mute), for: .key(number: 1), layer: 0)
        configuration.set(.mouse(.rightClick), for: .knob(number: 1, part: .press), layer: 2)
        configuration.setLighting(.perKey(mode: 3, colors: KeyColor.defaultKeyColors), layer: 1)
        guard case .saved(let saved, let check) = try await Self.save(configuration, on: device) else {
            Issue.record("not saved")
            return
        }
        #expect(check == .matched)
        #expect(!saved.hasUnsavedChanges)
        #expect(saved.action(.key(number: 1), layer: 0) == .media(.mute))
        #expect(device.writes == [configuration])
        // Only the layers that changed are read back.
        #expect(device.reads == [0, 2])
        #expect(device.lightingReads == [1])

        device.failWrite = .writeFailed(code: 7)
        await #expect(throws: KeyboardDeviceError.writeFailed(code: 7)) {
            try await Self.save(configuration, on: device)
        }
    }

    /// A change the keyboard keeps otherwise stays changed, with the user's value; the others are saved.
    @Test func aChangeThatReadsBackOtherwiseStaysChanged() async throws {
        let device = FakeDevice()
        device.keeps = { $0 == .media(.mute) ? .unassigned : $0 }
        var configuration = KeyboardConfiguration(layerCount: 3)
        configuration.set(.media(.mute), for: .key(number: 2), layer: 1)
        configuration.set(.media(.volumeUp), for: .key(number: 3), layer: 1)
        configuration.set(.mouse(.leftClick), for: .key(number: 1), layer: 0)
        configuration.setLighting(.perKey(mode: 2, colors: KeyColor.defaultKeyColors), layer: 0)
        guard case .saved(let saved, let check) = try await Self.save(configuration, on: device) else {
            Issue.record("not saved")
            return
        }
        #expect(check == .differs(controls: [1: [.key(number: 2)]], lighting: []))
        #expect(saved.isChanged(.key(number: 2), layer: 1))
        #expect(saved.action(.key(number: 2), layer: 1) == .media(.mute))
        #expect(!saved.isChanged(.key(number: 3), layer: 1))
        #expect(!saved.isChanged(.key(number: 1), layer: 0))
        #expect(!saved.layers[0].lightingChanged)
        #expect(saved.hasUnsavedChanges)
    }

    @Test func lightsThatReadBackOtherwiseStayChanged() async throws {
        let device = FakeDevice()
        device.keepsLighting = { _ in .perKey(mode: 0, colors: KeyColor.defaultKeyColors) }
        var configuration = KeyboardConfiguration(layerCount: 3)
        configuration.setLighting(.perKey(mode: 4, colors: KeyColor.defaultKeyColors), layer: 2)
        configuration.set(.media(.mute), for: .key(number: 1), layer: 2)
        guard case .saved(let saved, let check) = try await Self.save(configuration, on: device) else {
            Issue.record("not saved")
            return
        }
        #expect(check == .differs(controls: [:], lighting: [2]))
        #expect(saved.layers[2].lightingChanged)
        #expect(saved.lighting(layer: 2) == .perKey(mode: 4, colors: KeyColor.defaultKeyColors))
        #expect(!saved.isChanged(.key(number: 1), layer: 2))
    }

    /// The write succeeded, so a read back that fails, or whose answer for a change doesn't come, can't tell — the
    /// changes are saved.
    @Test func aReadBackThatCantTell() async throws {
        var configuration = KeyboardConfiguration(layerCount: 3)
        configuration.set(.media(.mute), for: .key(number: 1), layer: 0)
        configuration.setLighting(.perKey(mode: 4, colors: KeyColor.defaultKeyColors), layer: 1)

        let failing = FakeDevice()
        failing.failRead = .noReply
        guard case .saved(let saved, let check) = try await Self.save(configuration, on: failing) else {
            Issue.record("not saved")
            return
        }
        #expect(check == .couldNotCheck)
        #expect(!saved.hasUnsavedChanges)

        let short = FakeDevice()
        short.unread = [0: [.key(number: 1)]]
        guard case .saved(let alsoSaved, let shortCheck) = try await Self.save(configuration, on: short) else {
            Issue.record("not saved")
            return
        }
        #expect(shortCheck == .couldNotCheck)
        #expect(!alsoSaved.hasUnsavedChanges)
    }

    /// The 8890 and a keyboard that doesn't answer read nothing back.
    @Test func keyboardsThatDontReadBackAreNotChecked() async throws {
        var configuration = KeyboardConfiguration(layerCount: 3)
        configuration.set(.media(.mute), for: .key(number: 1), layer: 0)
        for commands in [CommandSet.packets(reportID: 3), .records(.unidentified)] {
            let device = FakeDevice()
            guard case .saved(let saved, let check) = try await Self.save(configuration, on: device, commands: commands) else {
                Issue.record("not saved")
                return
            }
            #expect(check == .notChecked)
            #expect(!saved.hasUnsavedChanges)
            #expect(device.reads.isEmpty && device.lightingReads.isEmpty)
        }
    }

    /// On a keyboard that reads back, a save with nothing to compare matches: legacy lights have no read.
    @Test func legacyLightsAreNotCompared() async throws {
        var lights = KeyboardConfiguration(layerCount: 3)
        lights.setLighting(.colorMode(color: .red, mode: 1), layer: 0)
        let device = FakeDevice()
        guard case .saved(let saved, let check) = try await Self.save(lights, on: device, commands: .records(.legacy)) else {
            Issue.record("not saved")
            return
        }
        #expect(check == .matched)
        #expect(!saved.hasUnsavedChanges)
        #expect(device.reads.isEmpty && device.lightingReads.isEmpty)
    }

    /// A control in a record beyond those the read asks for isn't compared: the other changes decide.
    @Test func aControlOutsideTheReadIsNotCompared() async throws {
        let knob = ControlID.knob(number: 1, part: .rotateRight)
        let device = FakeDevice()
        device.outside = [knob]
        device.keeps = { _ in .unassigned }
        var configuration = KeyboardConfiguration(layerCount: 3)
        configuration.set(.media(.mute), for: knob, layer: 1)
        guard case .saved(let saved, let check) = try await Self.save(configuration, on: device, commands: .records(.legacy)) else {
            Issue.record("not saved")
            return
        }
        #expect(check == .matched)
        #expect(!saved.hasUnsavedChanges)
        #expect(device.reads == [1])

        configuration.set(.media(.volumeUp), for: .key(number: 1), layer: 1)
        let unsure = FakeDevice()
        unsure.outside = [knob]
        unsure.unread = [1: [.key(number: 1)]]
        guard case .saved(_, let unsureCheck) = try await Self.save(configuration, on: unsure, commands: .records(.legacy)) else {
            Issue.record("not saved")
            return
        }
        #expect(unsureCheck == .couldNotCheck)
    }
}

final class FakeOptions: KeyboardOptionsRepository, @unchecked Sendable {
    var kept: [KeyboardModel: KeyboardOptions] = [:]
    var known: [KeyboardModel] = []

    func options(for model: KeyboardModel) -> KeyboardOptions { kept[model] ?? .defaults(for: model) }
    func save(_ options: KeyboardOptions, for model: KeyboardModel) { kept[model] = options }
    func knownModels() -> [KeyboardModel] { known }
    func remember(_ model: KeyboardModel) { if !known.contains(model) { known.append(model) } }
}

struct RearrangeTests {
    static let layout = KeyboardLayout(id: "test", controls: [.key(number: 1), .key(number: 2), .key(number: 3)])
    static let capabilities = KeyboardCapabilities(commands: .records(.standard))

    @Test func twoKeysTradeActions() {
        var configuration = KeyboardConfiguration(layerCount: 3)
        configuration.applyRead([.key(number: 1): .media(.mute), .key(number: 2): .media(.playPause)], layer: 1)
        let outcome = RearrangeUseCase().execute(
            [.key(number: 1): .key(number: 2), .key(number: 2): .key(number: 1)], in: &configuration, layer: 1,
            capabilities: Self.capabilities)
        #expect(outcome == .applied)
        #expect(configuration.action(.key(number: 1), layer: 1) == .media(.playPause))
        #expect(configuration.action(.key(number: 2), layer: 1) == .media(.mute))
        #expect(configuration.isChanged(.key(number: 1), layer: 1) && configuration.isChanged(.key(number: 2), layer: 1))
    }

    @Test func whatIsntKnownMovesAsNothing() {
        var configuration = KeyboardConfiguration(layerCount: 1)
        configuration.set(.media(.mute), for: .key(number: 1), layer: 0)
        _ = RearrangeUseCase().execute(
            [.key(number: 1): .key(number: 2), .key(number: 2): .key(number: 1)], in: &configuration, layer: 0,
            capabilities: Self.capabilities)
        #expect(configuration.action(.key(number: 1), layer: 0) == .unassigned)
        #expect(configuration.action(.key(number: 2), layer: 0) == .media(.mute))
        // Two keys the app knows nothing of stay as they are.
        _ = RearrangeUseCase().execute(
            [.key(number: 3): .key(number: 4), .key(number: 4): .key(number: 3)], in: &configuration, layer: 0,
            capabilities: Self.capabilities)
        #expect(configuration.action(.key(number: 3), layer: 0) == nil)
        #expect(!configuration.isChanged(.key(number: 3), layer: 0))
    }

    @Test func movesMustGiveEveryControlOneAction() {
        var configuration = KeyboardConfiguration(layerCount: 1)
        let outcome = RearrangeUseCase().execute(
            [.key(number: 1): .key(number: 2)], in: &configuration, layer: 0, capabilities: Self.capabilities)
        #expect(outcome == .unsupported)
        // The 8890 has no knob press-and-turn.
        let k8890 = KeyboardCapabilities(commands: .packets(reportID: 3))
        let knob = ControlID.knob(number: 1, part: .pressRotateLeft)
        #expect(RearrangeUseCase().execute([.key(number: 1): knob, knob: .key(number: 1)], in: &configuration, layer: 0,
                                           capabilities: k8890) == .unsupported)
    }
}

struct OptionTests {
    @Test func modelsAreKeptByWhatTheKeyboardTells() {
        let usb = USBIdentity(vendorID: 0x1189, productID: 0x8840)
        let models: [KeyboardModel] = [
            .k8890(usb: USBIdentity(vendorID: 0x1189, productID: 0x8890), reportID: 0),
            .identified(usb: usb, identity: KeyboardIdentity(keyCount: 3, knobCount: 1, type: 77)),
            .unidentified(usb: usb),
        ]
        #expect(models.map(\.storageKey) == ["1189:8890/r0", "1189:8840/3-1-77", "1189:8840"])
        #expect(models.map { KeyboardModel(storageKey: $0.storageKey) } == models)
        #expect(KeyboardModel(storageKey: "nonsense") == nil)
        #expect(KeyboardModel(usb: usb, identification: KeyboardIdentification(commands: .records(.unidentified), identity: nil))
            == .unidentified(usb: usb))
    }

    @Test func the8890StartsWithWhatWasSeenToWork() {
        let usb = USBIdentity(vendorID: 0x1189, productID: 0x8890)
        #expect(KeyboardOptions.defaults(for: .k8890(usb: usb, reportID: 3)).functionKeys)
        #expect(!KeyboardOptions.defaults(for: .k8890(usb: usb, reportID: 0)).functionKeys)
        #expect(KeyboardOptions.defaults(for: .k8890(usb: usb, reportID: 3)).mediaKeys)
        #expect(!KeyboardOptions.defaults(for: .k8890(usb: usb, reportID: 2)).mediaKeys)
        #expect(KeyboardOptions.defaults(for: .k8890(usb: usb, reportID: 2)).preventsLightingKeyRepeat)
    }

    @Test func the8890sExtensionsOpenKeys() {
        let plain = KeyboardCapabilities(commands: .packets(reportID: 3))
        #expect(!plain.takes(key: 0x68))
        #expect(plain.mediaKeys == MediaKey.basic)
        let opened = KeyboardCapabilities(commands: .packets(reportID: 3), extensions: [.functionKeys, .mediaKeys])
        #expect(opened.takes(key: 0x68) && opened.takes(key: 0x73) && !opened.takes(key: 0x74))
        #expect(opened.mediaKeys == MediaKey.all)
        // Report ID 0 has codes for six media keys only; a 884x keyboard takes no extension.
        let zero = KeyboardCapabilities(commands: .packets(reportID: 0), extensions: [.functionKeys, .mediaKeys])
        #expect(zero.takes(key: 0x68))
        #expect(zero.mediaKeys == MediaKey.basic)
        #expect(KeyboardCapabilities(commands: .records(.legacy), extensions: [.mediaKeys]).extensions.isEmpty)
    }
}
