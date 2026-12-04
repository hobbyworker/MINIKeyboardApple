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
}
