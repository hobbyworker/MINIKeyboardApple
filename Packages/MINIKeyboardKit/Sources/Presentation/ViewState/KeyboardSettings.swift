import Foundation
import Domain

/// How the app talks to a 884x keyboard that answers identification, as the user picks it.
public enum CommunicationChoice: CaseIterable, Hashable, Sendable {
    /// By the keyboard's type; a type the app hasn't been tried on is asked in both formats.
    case automatic
    case legacy
    case standard

    init(_ choice: RecordFormatChoice) {
        self = switch choice {
        case .automatic: .automatic
        case .legacy: .legacy
        case .standard: .standard
        }
    }

    var recordFormat: RecordFormatChoice {
        switch self {
        case .automatic: .automatic
        case .legacy: .legacy
        case .standard: .standard
        }
    }
}

/// The records a keyboard is talked to in.
public enum CommunicationFormat: Hashable, Sendable {
    case standard, legacy
}

/// How the app talks to a 884x keyboard that answers: what the user picked and, while it is connected, what is in use
/// and how that was settled.
public struct CommunicationState: Hashable, Sendable {
    public enum Settlement: Hashable, Sendable {
        /// By its type, which the app knows.
        case byType
        /// As the user picked.
        case chosen
        /// It answered a read in this format.
        case answered
        /// It answered a read in neither format; this is what its type suggests.
        case unanswered
    }

    public let choice: CommunicationChoice
    /// Nil while the keyboard isn't connected.
    public let inUse: CommunicationFormat?
    public let settlement: Settlement?

    init(choice: RecordFormatChoice, identification: KeyboardIdentification?) {
        self.choice = CommunicationChoice(choice)
        let format: CommunicationFormat? = switch identification?.commands {
        case .records(.standard)?: .standard
        case .records(.legacy)?: .legacy
        default: nil
        }
        inUse = format
        settlement = switch (format, identification?.settlement) {
        case (nil, _), (_, nil): nil
        case (_, .byType?): .byType
        case (_, .chosen?): .chosen
        case (_, .answered?): .answered
        case (_, .unanswered?): .unanswered
        }
    }
}

/// What the 1189:8890 can be given beyond its vendor tool.
public enum KeyExtension: CaseIterable, Hashable, Sendable {
    /// F13–F24.
    case functionKeys
    /// The other fifteen media keys.
    case mediaKeys

    init(_ extension: K8890Extension) {
        self = switch `extension` {
        case .functionKeys: .functionKeys
        case .mediaKeys: .mediaKeys
        }
    }

    var domain: K8890Extension {
        switch self {
        case .functionKeys: .functionKeys
        case .mediaKeys: .mediaKeys
        }
    }
}

/// Whether an extension was seen to work on a keyboard of the report ID.
public enum ExtensionAvailability: Hashable, Sendable {
    case tested
    /// It can be written, but nobody has seen it work on the report ID: it comes with a warning.
    case untested
    /// What to write isn't known: it can't be turned on.
    case unavailable

    init(_ availability: K8890Extension.Availability) {
        self = switch availability {
        case .tested: .tested
        case .untested: .untested
        case .unavailable: .unavailable
        }
    }
}

public struct ExtensionSetting: Hashable, Sendable, Identifiable {
    public let kind: KeyExtension
    public let isOn: Bool
    public let availability: ExtensionAvailability

    public var id: KeyExtension { kind }
}

/// One keyboard's options in Settings ▸ Keyboards: a keyboard connected before, or the one connected now.
public struct KeyboardSettings: Hashable, Sendable, Identifiable {
    public enum Kind: Hashable, Sendable {
        case k8890(reportID: Int, preventsLightingKeyRepeat: Bool, extensions: [ExtensionSetting])
        case identified(keys: Int, knobs: Int, type: Int, communication: CommunicationState)
    }

    /// What the ID of a simulated keyboard starts with.
    static let simulatorPrefix = "simulator:"

    /// Which keyboard it is (`KeyboardModel.storageKey`, after `simulatorPrefix` for a simulated one).
    public let id: String
    /// "1189:8890".
    public let usb: String
    public let kind: Kind
    public let isConnected: Bool
    /// A simulated keyboard, whose options are its own and kept only while the app runs.
    public let isSimulated: Bool

    init(model: KeyboardModel, options: KeyboardOptions, isSimulated: Bool = false,
         connected identification: KeyboardIdentification?) {
        id = isSimulated ? Self.simulatorPrefix + model.storageKey : model.storageKey
        usb = model.usb.description
        isConnected = identification != nil
        self.isSimulated = isSimulated
        switch model {
        case .k8890(_, let reportID):
            let extensions = K8890Extension.allCases.map { `extension` in
                let availability = `extension`.availability(reportID: reportID)
                return ExtensionSetting(
                    kind: KeyExtension(`extension`), isOn: availability != .unavailable && options.isOn(`extension`),
                    availability: ExtensionAvailability(availability))
            }
            kind = .k8890(reportID: Int(reportID), preventsLightingKeyRepeat: options.preventsLightingKeyRepeat, extensions: extensions)
        case .identified(_, let identity):
            kind = .identified(
                keys: identity.keyCount, knobs: identity.knobCount, type: identity.type,
                communication: CommunicationState(choice: options.recordFormat, identification: identification))
        case .unidentified:
            // Not listed: nothing applies (`KeyboardModel.hasOptions`).
            kind = .identified(keys: 0, knobs: 0, type: 0,
                               communication: CommunicationState(choice: .automatic, identification: nil))
        }
    }
}
