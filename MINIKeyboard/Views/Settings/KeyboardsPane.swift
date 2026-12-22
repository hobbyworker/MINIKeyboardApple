import SwiftUI
import Presentation

/// Settings ▸ Keyboards: each keyboard's options — the keyboards connected before, and the one connected now. A
/// keyboard is told apart by what it tells (`KeyboardSettings`): two that tell the same share their options.
struct KeyboardsPane: View {
    @Environment(KeyboardEditorViewModel.self) private var editor
    /// Empty until the user picks one: then the one connected, or else the first.
    @State private var chosenID = ""

    var body: some View {
        let keyboards = editor.keyboardSettings
        Form {
            if let keyboard = chosen(in: keyboards) {
                Section {
                    Picker("Keyboard", selection: Binding(get: { keyboard.id }, set: { chosenID = $0 })) {
                        ForEach(keyboards) { item in
                            item.title.tag(item.id)
                        }
                    }
                    .pickerStyle(.menu)
                    // The name needs the whole row: its end, the type, tells keyboards apart.
                    .labelsHidden()
                } header: {
                    Text("Keyboard")
                } footer: {
                    Text("Keyboards appear here once they have been connected. Keyboards that report the same share their options.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                switch keyboard.kind {
                case .k8890(let reportID, let prevents, let extensions):
                    K8890Options(id: keyboard.id, reportID: reportID, preventsLightingKeyRepeat: prevents, extensions: extensions)
                case .identified(_, _, _, let communication):
                    CommunicationSection(id: keyboard.id, communication: communication)
                }
            } else {
                Section {
                    Text("Keyboards appear here once they have been connected.")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .formStyle(.grouped)
    }

    private func chosen(in keyboards: [KeyboardSettings]) -> KeyboardSettings? {
        keyboards.first { $0.id == chosenID } ?? keyboards.first(where: \.isConnected) ?? keyboards.first
    }
}

private extension KeyboardSettings {
    /// "1189:8890 · Report ID 3", "1189:8840 · Keys: 3 · Knobs: 1 · Type 77" — and whether it is connected, or the
    /// simulated keyboard.
    var title: Text {
        let model = switch kind {
        case .k8890(let reportID, _, _): Text("\(usb) · \(Text("Report ID \(reportID)"))")
        case .identified(let keys, let knobs, let type, _): Text("\(usb) · \(Text("Keys: \(keys) · Knobs: \(knobs) · Type \(type)"))")
        }
        if isSimulated { return Text("\(model) (Simulator)") }
        return isConnected ? Text("\(model) (Connected)") : model
    }
}

/// The 1189:8890's options: the lighting workaround, and keys beyond its vendor tool — on, off or not there, by what
/// was seen to work on its report ID.
private struct K8890Options: View {
    @Environment(KeyboardEditorViewModel.self) private var editor
    let id: String
    let reportID: Int
    let preventsLightingKeyRepeat: Bool
    let extensions: [ExtensionSetting]

    var body: some View {
        Section {
            Toggle("Prevent key repeat after changing the lighting", isOn: Binding(
                get: { preventsLightingKeyRepeat }, set: { editor.setPreventsLightingKeyRepeat($0, for: id) }))
        } header: {
            Text("Firmware Workarounds")
        } footer: {
            Text("After its lighting is saved, the 1189:8890 keyboard repeats a key's first stroke without end when the key is pressed (its maker's software does the same). With this on, the app sends one more save after the lighting to stop that; the keys stay as they were. Off, the app sends just what the maker's software sends.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        Section {
            ForEach(extensions) { setting in
                VStack(alignment: .leading, spacing: 4) {
                    Toggle(setting.kind.title, isOn: Binding(
                        get: { setting.isOn }, set: { editor.setExtension(setting.kind, $0, for: id) }))
                        .disabled(setting.availability == .unavailable)
                    availability(setting)
                        .font(.caption)
                }
            }
        } header: {
            Text("Beyond the Maker’s Software")
        } footer: {
            Text("The maker’s software doesn’t offer these. The app sends them in the keyboard’s own form; whether the keyboard acts on them is up to its firmware.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder private func availability(_ setting: ExtensionSetting) -> some View {
        switch setting.availability {
        case .tested:
            Label { Text("Tested with report ID \(reportID).") } icon: { Image(systemName: "checkmark.circle.fill") }
                .foregroundStyle(.green)
        case .untested:
            Label {
                Text("Not tested with report ID \(reportID) — it may not work.")
            } icon: {
                Image(systemName: "exclamationmark.triangle.fill")
            }
            .foregroundStyle(.orange)
        case .unavailable:
            Text("Report ID \(reportID): what to send for these keys isn’t known, so they can’t be added.")
                .foregroundStyle(.secondary)
        }
    }
}

/// How the app talks to a 884x keyboard that answers: by its type, or as the user picks.
struct CommunicationSection: View {
    @Environment(KeyboardEditorViewModel.self) private var editor
    let id: String
    let communication: CommunicationState

    var body: some View {
        Section {
            Picker("Communication", selection: Binding(
                get: { communication.choice }, set: { choice in Task { await editor.setCommunication(choice, for: id) } })) {
                ForEach(CommunicationChoice.allCases, id: \.self) { choice in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(choice.title)
                        Text(choice.detail)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .tag(choice)
                }
            }
            .pickerStyle(.radioGroup)
            .labelsHidden()
            .disabled(!editor.canChangeCommunication)
            if let status = communication.status {
                status
                    .font(.caption)
                    .foregroundStyle(communication.settlement == .unanswered ? Color.orange : Color.secondary)
            }
        } header: {
            Text("Communication")
        } footer: {
            Text("If keys don’t read or save right, try another. While the keyboard is connected, changing this reads it again.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}

extension CommunicationChoice {
    var title: LocalizedStringKey {
        switch self {
        case .automatic: "Automatic"
        case .legacy: "Legacy"
        case .standard: "Standard"
        }
    }

    var detail: LocalizedStringKey {
        switch self {
        case .automatic: "By the type the keyboard reports. A type not tested yet is asked both ways, and talked to the way it answers."
        case .legacy: "The older format, used by keyboards that report a type below 10."
        case .standard: "The newer format, used by keyboards that report type 10 or above."
        }
    }
}

extension CommunicationState {
    /// What is in use while the keyboard is connected, and why.
    var status: Text? {
        guard let inUse, let settlement else { return nil }
        let format = inUse == .standard ? Text("Standard") : Text("Legacy")
        return switch settlement {
        case .byType: Text("In use: \(format) — by the type the keyboard reports.")
        case .chosen: Text("In use: \(format) — as chosen.")
        case .answered: Text("In use: \(format) — the keyboard answered it.")
        case .unanswered: Text("In use: \(format) — the keyboard answered neither way, so this is a guess.")
        }
    }
}

extension KeyExtension {
    var title: LocalizedStringKey {
        switch self {
        case .functionKeys: "F13–F24"
        case .mediaKeys: "More media keys"
        }
    }
}
