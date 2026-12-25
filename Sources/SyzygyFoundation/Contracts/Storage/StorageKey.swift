/// A generic typed storage key.
///
/// The value's `Codable` conformance defines how it is converted to and from its
/// stored form, so no converter is passed to `StorageProvider` calls.
///
/// Hashable conformance is based on `identifier` only; the phantom type
/// ensures keys for different value types cannot be confused at the call site.
public struct StorageKey<T: Codable & Sendable>: Equatable, Hashable, Sendable {
    /// The name the value is stored under.
    public let identifier: String
    /// Returned by `StorageProvider.get(_:)` when nothing is stored.
    public let defaultValue: T?

    /// Creates a key with an identifier and an optional default value.
    public init(identifier: String, defaultValue: T? = nil) {
        self.identifier = identifier
        self.defaultValue = defaultValue
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(identifier)
    }

    public static func == (lhs: StorageKey<T>, rhs: StorageKey<T>) -> Bool {
        lhs.identifier == rhs.identifier
    }
}
