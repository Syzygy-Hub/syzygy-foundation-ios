/// The state of a screen or value that is loaded asynchronously.
///
/// A refresh keeps the last value, so it can stay on screen while loading or after a failure.
public enum LoadState<T> {
    /// Loading, with the last loaded value when this is a refresh.
    case loading(previous: T?)
    /// Loaded successfully.
    case loaded(value: T)
    /// Loaded successfully, with nothing to show.
    case empty
    /// Loading failed; `previous` is the last loaded value, if any.
    case failed(error: any SyzygyError, previous: T?)

    /// Creates a new state: `loading` with no previous value.
    public init() {
        self = .loading(previous: nil)
    }

    /// The loaded value, else the previous one, else `nil`.
    public var value: T? {
        switch self {
        case .loaded(let value): value
        case .loading(let previous), .failed(_, let previous): previous
        case .empty: nil
        }
    }

    /// The error, only when failed.
    public var error: (any SyzygyError)? {
        if case .failed(let error, _) = self { return error }
        return nil
    }

    /// True only when loading.
    public var isLoading: Bool {
        if case .loading = self { return true }
        return false
    }

    /// `loading`, keeping the current value.
    public func startLoading() -> LoadState<T> {
        .loading(previous: value)
    }

    /// `empty` when `isEmpty` is true, else `loaded` with `newValue`.
    public func succeed(_ newValue: T, isEmpty: Bool = false) -> LoadState<T> {
        isEmpty ? .empty : .loaded(value: newValue)
    }

    /// `failed` with `error`, keeping the current value.
    public func fail(_ error: any SyzygyError) -> LoadState<T> {
        .failed(error: error, previous: value)
    }

    /// Transforms `value` / `previous`, keeping the state and error.
    public func map<U>(_ transform: (T) -> U) -> LoadState<U> {
        switch self {
        case .loading(let previous): .loading(previous: previous.map(transform))
        case .loaded(let value): .loaded(value: transform(value))
        case .empty: .empty
        case .failed(let error, let previous): .failed(error: error, previous: previous.map(transform))
        }
    }
}

extension LoadState: Sendable where T: Sendable {}

extension LoadState: Equatable where T: Equatable {
    /// Errors match when their code and message match.
    public static func == (lhs: LoadState<T>, rhs: LoadState<T>) -> Bool {
        switch (lhs, rhs) {
        case let (.loading(a), .loading(b)): a == b
        case let (.loaded(a), .loaded(b)): a == b
        case (.empty, .empty): true
        case let (.failed(first, a), .failed(second, b)):
            first.code == second.code && first.message == second.message && a == b
        default: false
        }
    }
}
