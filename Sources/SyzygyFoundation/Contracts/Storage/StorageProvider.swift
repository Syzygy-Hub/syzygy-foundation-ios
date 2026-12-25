/// Contract for persistent or in-memory key–value storage.
///
/// Every operation is asynchronous and may fail. Values are identified by
/// `StorageKey.identifier`.
public protocol StorageProvider: Sendable {
    /// Returns the stored value, else `key.defaultValue`, else `nil`.
    ///
    /// - Throws: `SyzygyStorageError.decodingFailed` when a stored value cannot
    ///   be decoded as `T`, or an implementation-specific error.
    func get<T: Codable & Sendable>(_ key: StorageKey<T>) async throws -> T?

    /// Stores `value` under the key, replacing any existing value.
    ///
    /// - Throws: `SyzygyStorageError.encodingFailed` when the value cannot be
    ///   encoded, or an implementation-specific error.
    func set<T: Codable & Sendable>(_ value: T, for key: StorageKey<T>) async throws

    /// Removes the value for the key. Removing a missing key succeeds.
    func remove<T: Codable & Sendable>(_ key: StorageKey<T>) async throws

    /// Removes all stored values.
    func clear() async throws
}
