import Foundation
import SyzygyFoundation

/// An in-memory storage provider that keeps each value as its encoded JSON string,
/// so that `Codable` conversions are exercised.
public final class MockStorageProvider: StorageProvider, @unchecked Sendable {
    private let lock = NSLock()
    private var values: [String: String] = [:]

    /// The encoded values by identifier. Set an entry directly to simulate corrupt data.
    public var storage: [String: String] {
        get { lock.withLock { values } }
        set { lock.withLock { values = newValue } }
    }

    public init() {}

    public func get<T: Codable & Sendable>(_ key: StorageKey<T>) async throws -> T? {
        guard let encoded = lock.withLock({ values[key.identifier] }) else { return key.defaultValue }
        do {
            return try JSONDecoder().decode(T.self, from: Data(encoded.utf8))
        } catch {
            throw SyzygyStorageError.decodingFailed(underlying: error)
        }
    }

    public func set<T: Codable & Sendable>(_ value: T, for key: StorageKey<T>) async throws {
        let encoded: String
        do {
            let data = try JSONEncoder().encode(value)
            guard let string = String(bytes: data, encoding: .utf8) else {
                throw SyzygyStorageError.encodingFailed(underlying: nil)
            }
            encoded = string
        } catch let error as SyzygyStorageError {
            throw error
        } catch {
            throw SyzygyStorageError.encodingFailed(underlying: error)
        }
        lock.withLock { values[key.identifier] = encoded }
    }

    public func remove<T: Codable & Sendable>(_ key: StorageKey<T>) async throws {
        lock.withLock { values[key.identifier] = nil }
    }

    public func clear() async throws {
        lock.withLock { values.removeAll() }
    }
}
