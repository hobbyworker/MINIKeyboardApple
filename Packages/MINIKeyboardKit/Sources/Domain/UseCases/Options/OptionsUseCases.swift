/// Each keyboard's options, and the keyboards whose options can be set: those connected before.
public struct KeyboardOptionsUseCase: Sendable {
    private let repository: any KeyboardOptionsRepository

    public init(repository: any KeyboardOptionsRepository) {
        self.repository = repository
    }

    public func options(for model: KeyboardModel) -> KeyboardOptions {
        repository.options(for: model)
    }

    public func save(_ options: KeyboardOptions, for model: KeyboardModel) {
        repository.save(options, for: model)
    }

    /// The keyboards connected before that have options, in order (`KeyboardModel.<`).
    public func knownModels() -> [KeyboardModel] {
        repository.knownModels().filter(\.hasOptions).sorted()
    }

    /// A keyboard on USB has been connected and identified. A simulated one isn't kept.
    public func remember(_ model: KeyboardModel) {
        guard model.hasOptions else { return }
        repository.remember(model)
    }
}
