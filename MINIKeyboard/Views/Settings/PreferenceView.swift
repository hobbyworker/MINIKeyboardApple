import SwiftUI

/// The Settings window: a sidebar with the everyday panes on top, a divider, then About and the panes
/// from outside the repository.
struct PreferenceView: View {
    /// In UserDefaults, so the app menu's About item can choose the About pane before it opens
    /// Settings.
    static let tabSelectionKey = "preferenceTab"

    /// The settings window's scene — the app menu's Settings… and About open it.
    static let windowID = "settings"

    /// Panes from outside the repository, after About — none in a build without them.
    var extraPanes: [ExtraPane] = []

    @AppStorage(Self.tabSelectionKey) private var selectionRaw = ""

    /// A stored pane that isn't listed — never chosen, removed, General in a build without
    /// updates, or a pane from outside in a build without it — falls back to the first one.
    private var selection: Binding<String> {
        Binding(
            get: {
                let listed = (PreferenceTab.primary + PreferenceTab.secondary).map(\.rawValue) + extraPanes.map(\.id)
                return listed.contains(selectionRaw) ? selectionRaw : listed[0]
            },
            set: { selectionRaw = $0 })
    }

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            Divider()
            detail
        }
        .frame(width: 700, height: 520)
    }

    private var sidebar: some View {
        List(selection: selection) {
            ForEach(PreferenceTab.primary) { tab in
                PreferenceLabel(tab: tab).tag(tab.rawValue)
            }
            // A row without a tag can't be selected.
            Divider()
            ForEach(PreferenceTab.secondary) { tab in
                PreferenceLabel(tab: tab).tag(tab.rawValue)
            }
            ForEach(extraPanes) { pane in
                PreferenceLabel(pane: pane).tag(pane.id)
            }
        }
        .listStyle(.sidebar)
        .frame(width: 200)
    }

    @ViewBuilder private var detail: some View {
        if let pane = extraPanes.first(where: { $0.id == selection.wrappedValue }) {
            pane.content()
        } else {
            switch PreferenceTab(rawValue: selection.wrappedValue) ?? .ui {
            case .general: GeneralPane()
            case .keyboards: KeyboardsPane()
            case .permissions:
                #if APP_STORE
                UIPane()  // not a tab there
                #else
                PermissionsPane()
                #endif
            case .ui: UIPane()
            case .about: AboutPane()
            }
        }
    }
}

/// Settings ▸ General: how the app itself behaves — in a build with updates, the update check.
private struct GeneralPane: View {
    var body: some View {
        Form {
            Section {
                AutomaticUpdatesToggle()
            } header: {
                Text("App")
            }
        }
        .formStyle(.grouped)
    }
}
