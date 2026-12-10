import SwiftUI
import Presentation

/// The keyboard's state, the layer, and reading and saving — and a button of the build's after Save, if it has one.
struct HeaderBar: View {
    @Environment(KeyboardEditorViewModel.self) private var editor
    var trailing: AnyView?

    var body: some View {
        @Bindable var editor = editor
        HStack(spacing: 16) {
            ConnectionStatusView()
            Spacer(minLength: 12)
            if editor.layerCount > 1 {
                Picker("Layer", selection: $editor.layer) {
                    ForEach(0..<editor.layerCount, id: \.self) { layer in
                        Text("Layer \(layer + 1)").tag(layer)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
                .disabled(!editor.isReady)
            }
            if editor.readsBack {
                Button {
                    Task { await editor.read() }
                } label: {
                    Label("Read", systemImage: "square.and.arrow.down.on.square")
                }
                .help(Text("Read from Keyboard"))
                .disabled(!editor.canRead)
            }
            SameSizeRow(spacing: 16) {
                Button {
                    Task { await editor.save() }
                } label: {
                    Label("Save", systemImage: "square.and.arrow.up")
                }
                .help(Text("Save to Keyboard"))
                .buttonStyle(.borderedProminent)
                .disabled(!editor.isReady || !editor.hasUnsavedChanges)
                if let trailing {
                    trailing
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
    }
}

/// Save and the build's button after it, side by side at one size — the larger one's (Save's, with its word). A view
/// that shows nothing takes no room and no spacing.
private struct SameSizeRow: Layout {
    var spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let (cell, count) = measure(subviews)
        guard count > 0 else { return .zero }
        return CGSize(width: cell.width * CGFloat(count) + spacing * CGFloat(count - 1), height: cell.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let (cell, _) = measure(subviews)
        var x = bounds.minX
        for subview in subviews {
            let shown = subview.sizeThatFits(.unspecified) != .zero
            subview.place(at: CGPoint(x: x, y: bounds.midY), anchor: .leading,
                          proposal: shown ? ProposedViewSize(cell) : .zero)
            if shown { x += cell.width + spacing }
        }
    }

    private func measure(_ subviews: Subviews) -> (cell: CGSize, count: Int) {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }.filter { $0 != .zero }
        let cell = sizes.reduce(CGSize.zero) { CGSize(width: max($0.width, $1.width), height: max($0.height, $1.height)) }
        return (cell, sizes.count)
    }
}

/// A dot, what the app is doing with the keyboard, and the keyboard's USB ID — with several plugged in, a menu to
/// choose which one the app opens.
struct ConnectionStatusView: View {
    @Environment(KeyboardEditorViewModel.self) private var editor
    @Environment(\.openURL) private var openURL
    @State private var showsInfo = false

    private static let inputMonitoring =
        URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent")!

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(color)
                .frame(width: 10, height: 10)
            VStack(alignment: .leading, spacing: 2) {
                title.font(.headline)
                detail
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            let choices = editor.keyboardChoices
            if !choices.isEmpty {
                Menu {
                    ForEach(choices) { choice in
                        Toggle(isOn: Binding(
                            get: { choice.isSelected },
                            set: { if $0 { Task { await editor.selectKeyboard(choice.id) } } }
                        )) {
                            Text(verbatim: choice.title)
                        }
                    }
                } label: {
                    Image(systemName: "chevron.up.chevron.down")
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
                .disabled(!editor.canSwitchKeyboard)
                .help(Text("Choose a Keyboard"))
                .accessibilityLabel(Text("Choose a Keyboard"))
            }
            switch editor.status {
            case .connected(_, _, _, let isIdentified, _):
                if let info = editor.keyboardInfo {
                    Button {
                        showsInfo = true
                    } label: {
                        Image(systemName: "info.circle")
                    }
                    .buttonStyle(.borderless)
                    .help(Text("Keyboard Information"))
                    .accessibilityLabel(Text("Keyboard Information"))
                    .popover(isPresented: $showsInfo, arrowEdge: .bottom) {
                        KeyboardInfoView(info: info)
                    }
                }
                if !isIdentified, editor.activity == nil {
                    Button("Retry") { Task { await editor.identify() } }
                }
            case .needsPermission:
                Button("Open Privacy & Security") { openURL(Self.inputMonitoring) }
                Button("Retry") { Task { await editor.retryConnection() } }
            case .openFailed:
                Button("Retry") { Task { await editor.retryConnection() } }
            case .searching:
                EmptyView()
            }
            if editor.activity != nil {
                ProgressView().controlSize(.small)
            }
        }
    }

    private var color: Color {
        switch editor.status {
        case .connected(_, _, _, _, true): .simulator
        case .connected(_, _, _, let isIdentified, _): isIdentified ? .green : .yellow
        case .needsPermission: .orange
        case .searching, .openFailed: .red
        }
    }

    @ViewBuilder private var title: some View {
        switch editor.status {
        case .searching:
            Text("Not Connected")
        case .needsPermission:
            Text("Input Monitoring is needed")
        case .openFailed:
            Text("The keyboard couldn’t be opened")
        case .connected(_, _, _, _, let isSimulated):
            switch editor.activity {
            case .identifying: Text("Asking the keyboard what it is…")
            case .reading: Text("Reading…")
            case .saving: Text("Saving…")
            case nil where isSimulated: Text("Simulated Keyboard")
            case nil: Text("Connected")
            }
        }
    }

    @ViewBuilder private var detail: some View {
        switch editor.status {
        case .searching:
            Text("Connect the keyboard via USB.")
        case .needsPermission:
            Text("Allow \(AppDisplayName.current) in Privacy & Security ▸ Input Monitoring.")
        case .openFailed(let code):
            Text(verbatim: String(format: "IOReturn 0x%08X", UInt32(bitPattern: code)))
        case .connected(let usb, let keys?, let knobs?, _, _):
            Text("\(usb) · \(Text("Keys: \(keys) · Knobs: \(knobs)"))")
        case .connected(let usb, _, _, _, _):
            Text(verbatim: usb)
        }
    }
}
