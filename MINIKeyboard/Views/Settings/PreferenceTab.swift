import SwiftUI

/// The Settings panes, with their names, pictures and colors.
enum PreferenceTab: String, CaseIterable, Identifiable {
    case general, ui, about

    var id: String { rawValue }

    /// The everyday panes, above a divider. General holds what the app sends a keyboard, and the update
    /// check in a build with updates.
    @MainActor static var primary: [PreferenceTab] { [.general, .ui] }
    static let secondary: [PreferenceTab] = [.about]

    var title: LocalizedStringKey {
        switch self {
        case .general: "General"
        case .ui: "UI"
        case .about: "About"
        }
    }

    fileprivate var systemImage: String {
        switch self {
        case .general: "gearshape.fill"
        case .ui: "paintbrush.fill"
        case .about: "info"
        }
    }

    fileprivate var color: Color {
        switch self {
        case .general: .blue
        case .ui: .pink
        case .about: .gray
        }
    }
}

/// A pane's name beside its picture on a colored tile.
struct PreferenceLabel: View {
    private let title: Text
    private let systemImage: String
    private let color: Color

    init(tab: PreferenceTab) {
        title = Text(tab.title)
        systemImage = tab.systemImage
        color = tab.color
    }

    /// A pane from outside the repository — its title already in the app's language, so not looked up again.
    init(pane: ExtraPane) {
        title = Text(verbatim: pane.title)
        systemImage = pane.systemImage
        color = pane.color
    }

    var body: some View {
        Label {
            title
        } icon: {
            Image(systemName: systemImage)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 22, height: 22)
                .background(RoundedRectangle(cornerRadius: 5).fill(color.gradient))
        }
    }
}
