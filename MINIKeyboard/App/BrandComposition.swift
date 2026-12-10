/// What this build adds from outside the repository: nothing. A build that adds something compiles a file of its own in
/// place of this one (its project leaves this file out), so what goes in is decided when the app is compiled — the source
/// never names it, and nothing is looked up by name.
enum BrandComposition {
    /// The panes Settings shows after About — none here.
    static var extraPaneProvider: (any ExtraPaneProvider.Type)? { nil }
}
