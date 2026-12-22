/// Which keyboard a keyboard's options belong to — as far as the keyboard tells. A 884x keyboard that answers
/// identification is its USB ID and its answer, the 1189:8890 its USB ID and the report ID its descriptor declares
/// (the firmware's branch), and a 884x keyboard that doesn't answer its USB ID alone. Two keyboards that tell the same
/// share their options: these keyboards carry no serial number.
public enum KeyboardModel: Hashable, Sendable, Comparable {
    case k8890(usb: USBIdentity, reportID: UInt8)
    case identified(usb: USBIdentity, identity: KeyboardIdentity)
    case unidentified(usb: USBIdentity)

    public init(usb: USBIdentity, identification: KeyboardIdentification) {
        switch (identification.commands, identification.identity) {
        case (.packets(let reportID), _): self = .k8890(usb: usb, reportID: reportID)
        case (_, let identity?): self = .identified(usb: usb, identity: identity)
        case (.records, nil): self = .unidentified(usb: usb)
        }
    }

    public var usb: USBIdentity {
        switch self {
        case .k8890(let usb, _), .identified(let usb, _), .unidentified(let usb): usb
        }
    }

    /// Whether any option applies — none does to a keyboard that doesn't answer.
    public var hasOptions: Bool {
        if case .unidentified = self { return false }
        return true
    }

    /// How it is kept: "1189:8890/r3", "1189:8840/3-1-77", "1189:8840".
    public var storageKey: String {
        switch self {
        case .k8890(let usb, let reportID): "\(usb)/r\(reportID)"
        case .identified(let usb, let identity): "\(usb)/\(identity.keyCount)-\(identity.knobCount)-\(identity.type)"
        case .unidentified(let usb): usb.description
        }
    }

    public init?(storageKey: String) {
        let parts = storageKey.split(separator: "/", omittingEmptySubsequences: false)
        let ids = parts[0].split(separator: ":")
        guard parts.count <= 2, ids.count == 2, let vendor = Int(ids[0], radix: 16), let product = Int(ids[1], radix: 16)
        else { return nil }
        let usb = USBIdentity(vendorID: vendor, productID: product)
        guard parts.count == 2 else {
            self = .unidentified(usb: usb)
            return
        }
        let rest = parts[1]
        if rest.hasPrefix("r") {
            guard let reportID = UInt8(rest.dropFirst()) else { return nil }
            self = .k8890(usb: usb, reportID: reportID)
            return
        }
        let numbers = rest.split(separator: "-").compactMap { Int($0) }
        guard numbers.count == 3 else { return nil }
        self = .identified(usb: usb, identity: KeyboardIdentity(keyCount: numbers[0], knobCount: numbers[1], type: numbers[2]))
    }

    /// By USB ID, then the 8890's report IDs 3, 0, 2 as the simulator lists them, then by answer.
    public static func < (lhs: KeyboardModel, rhs: KeyboardModel) -> Bool {
        func order(_ model: KeyboardModel) -> (Int, Int, Int, Int, Int, Int) {
            let usb = (model.usb.vendorID << 16) | model.usb.productID
            switch model {
            case .k8890(_, let reportID): return (usb, 0, [3, 0, 2].firstIndex(of: Int(reportID)) ?? Int(reportID) + 3, 0, 0, 0)
            case .identified(_, let identity): return (usb, 1, 0, identity.keyCount, identity.knobCount, identity.type)
            case .unidentified: return (usb, 2, 0, 0, 0, 0)
            }
        }
        return order(lhs) < order(rhs)
    }
}

/// How a 884x keyboard that answers identification is talked to.
public enum RecordFormatChoice: String, CaseIterable, Hashable, Sendable {
    /// By its type: 10 and above the standard records, below 10 the legacy ones (the cross-platform app's later builds'
    /// rule). A type the app hasn't been tried on is asked in that format first and, when it doesn't answer, in the
    /// other.
    case automatic
    case legacy
    case standard
}

/// How far a keyboard answered a read in one format.
public struct ReadAnswer: Hashable, Sendable {
    /// The records that came.
    public let records: Int
    /// Whether they were all that were asked for.
    public let isWhole: Bool

    public init(records: Int, isWhole: Bool) {
        self.records = records
        self.isWhole = isWhole
    }

    public static let nothing = ReadAnswer(records: 0, isWhole: false)
}

/// How the format a 884x keyboard is talked in was settled.
public enum FormatSettlement: Hashable, Sendable {
    /// By the keyboard's type, which the app knows — or there was no choice: the 8890, or a keyboard that doesn't answer.
    case byType
    /// The user chose it.
    case chosen
    /// Asked: the keyboard answered a read in it.
    case answered
    /// Asked in both formats, the keyboard answered neither: the format its type suggests stands.
    case unanswered
}

/// What a 1189:8890 can be given beyond what the vendor's Windows tool offers.
public enum K8890Extension: CaseIterable, Hashable, Sendable {
    /// F13–F24 (0x68–0x73): the key packet carries the key's usage as it is.
    case functionKeys
    /// The cross-platform app's other fifteen media keys: report ID 3 takes any consumer usage in two bytes. The other
    /// report IDs take codes of their own, known for six keys only.
    case mediaKeys

    public enum Availability: Hashable, Sendable {
        /// Seen to work on a keyboard of this report ID.
        case tested
        /// It can be written, but nobody has seen it work on this report ID.
        case untested
        /// What to write isn't known.
        case unavailable
    }

    /// F13–F24 and the media keys were seen to work on a report ID 3 keyboard — the media keys' usages arrive as written,
    /// with a second byte of 01 or 02.
    public func availability(reportID: UInt8) -> Availability {
        switch (self, reportID) {
        case (.functionKeys, 3): .tested
        case (.functionKeys, _): .untested
        case (.mediaKeys, 3): .tested
        case (.mediaKeys, _): .unavailable
        }
    }
}

/// The options of one keyboard (`KeyboardModel`). Each applies to the keyboards it names; the rest are kept as they are.
public struct KeyboardOptions: Hashable, Sendable {
    /// A 884x keyboard that answers identification.
    public var recordFormat: RecordFormatChoice
    /// The 1189:8890: after a lighting save, one more save with no key in it, which stops the key repeat that save
    /// leaves (`K8890Packets.downloadLighting`).
    public var preventsLightingKeyRepeat: Bool
    /// The 1189:8890: F13–F24.
    public var functionKeys: Bool
    /// The 1189:8890: the other media keys — report ID 3 only.
    public var mediaKeys: Bool

    public init(recordFormat: RecordFormatChoice, preventsLightingKeyRepeat: Bool, functionKeys: Bool, mediaKeys: Bool) {
        self.recordFormat = recordFormat
        self.preventsLightingKeyRepeat = preventsLightingKeyRepeat
        self.functionKeys = functionKeys
        self.mediaKeys = mediaKeys
    }

    /// What a keyboard starts with: the format by its type, the workaround on, and what was seen to work on its report ID.
    public static func defaults(for model: KeyboardModel) -> KeyboardOptions {
        var reportID: UInt8?
        if case .k8890(_, let id) = model { reportID = id }
        return KeyboardOptions(
            recordFormat: .automatic, preventsLightingKeyRepeat: true,
            functionKeys: reportID.map { K8890Extension.functionKeys.availability(reportID: $0) == .tested } ?? false,
            mediaKeys: reportID.map { K8890Extension.mediaKeys.availability(reportID: $0) == .tested } ?? false)
    }

    public func isOn(_ extension: K8890Extension) -> Bool {
        switch `extension` {
        case .functionKeys: functionKeys
        case .mediaKeys: mediaKeys
        }
    }

    public mutating func set(_ extension: K8890Extension, _ isOn: Bool) {
        switch `extension` {
        case .functionKeys: functionKeys = isOn
        case .mediaKeys: mediaKeys = isOn
        }
    }
}
