import SwiftUI

/// A Settings pane from outside this repository. Which ones a build has is decided when it is compiled
/// (`BrandComposition`); a checkout has none, and Settings simply has fewer panes. The pane brings its own words — its
/// title arrives already in the app's language.
struct ExtraPane: Identifiable {
    /// Also what the sidebar remembers (`PreferenceView.tabSelectionKey`) — never one of `PreferenceTab`'s.
    let id: String
    let title: String
    let systemImage: String
    let color: Color
    let content: @MainActor () -> AnyView
}

/// What a pane from outside the repository is told about the app it is in.
struct ExtraPaneContext {
    /// The app's name as the user sees it.
    let appName: String
}

/// The panes a build adds to Settings — after About, in this order.
protocol ExtraPaneProvider {
    @MainActor static func panes(in context: ExtraPaneContext) -> [ExtraPane]

    /// A keyboard on USB took a save. What the build says then, in a line under the main window's header, or nil.
    /// `openPane` opens Settings on one of the build's panes; `close` takes the line down.
    @MainActor static func keyboardSaved(
        in context: ExtraPaneContext, openPane: @escaping @MainActor (String) -> Void,
        close: @escaping @MainActor () -> Void
    ) -> AnyView?

    /// A button of the build's in the main window's header, right of Save — or nil. `openPane` opens Settings on one of
    /// the build's panes. The view decides for itself whether it shows. It is offered Save's size: a label that fills
    /// what it is given (`.frame(maxWidth: .infinity, maxHeight: .infinity)`) makes the button as tall and wide as Save.
    @MainActor static func headerButton(
        in context: ExtraPaneContext, openPane: @escaping @MainActor (String) -> Void
    ) -> AnyView?
}

extension ExtraPaneProvider {
    /// No button.
    @MainActor static func headerButton(
        in context: ExtraPaneContext, openPane: @escaping @MainActor (String) -> Void
    ) -> AnyView? { nil }

    /// Nothing to say.
    @MainActor static func keyboardSaved(
        in context: ExtraPaneContext, openPane: @escaping @MainActor (String) -> Void,
        close: @escaping @MainActor () -> Void
    ) -> AnyView? { nil }
}
