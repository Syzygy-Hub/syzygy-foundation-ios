import Testing
import SyzygyFoundation
import SyzygyFoundationTesting

@Suite struct MockStorageProviderTests {
    private struct Profile: Codable, Equatable {
        let name: String
        let age: Int
    }

    private let key = StorageKey<String>(identifier: "test-key")

    // storage.missing-returns-default
    @Test func missingKeyReturnsDefault() async throws {
        let store = MockStorageProvider()
        let keyed = StorageKey<Int>(identifier: "count", defaultValue: 7)
        #expect(try await store.get(keyed) == 7)
    }

    // storage.missing-no-default-returns-null
    @Test func missingKeyWithoutDefaultReturnsNil() async throws {
        let store = MockStorageProvider()
        #expect(try await store.get(key) == nil)
    }

    // storage.roundtrip
    @Test func roundTripsValues() async throws {
        let store = MockStorageProvider()
        let profile = StorageKey<Profile>(identifier: "profile")
        try await store.set("hello", for: key)
        try await store.set(Profile(name: "A", age: 3), for: profile)
        #expect(try await store.get(key) == "hello")
        #expect(try await store.get(profile) == Profile(name: "A", age: 3))
        #expect(store.storage["test-key"] == "\"hello\"")
    }

    // storage.corrupt-value-fails-decoding_failed
    @Test func corruptValueFailsWithDecodingFailed() async {
        let store = MockStorageProvider()
        let keyed = StorageKey<Int>(identifier: "count", defaultValue: 7)
        store.storage["count"] = "not a number"
        let error = await #expect(throws: SyzygyStorageError.self) { try await store.get(keyed) }
        #expect(error?.code == .decodingFailed)
        #expect(error?.underlyingError != nil)
    }

    @Test func unencodableValueFailsWithEncodingFailed() async {
        let store = MockStorageProvider()
        let ratio = StorageKey<Double>(identifier: "ratio")
        let error = await #expect(throws: SyzygyStorageError.self) {
            try await store.set(Double.nan, for: ratio)
        }
        #expect(error?.code == .encodingFailed)
    }

    @Test func removeDeletesTheValue() async throws {
        let store = MockStorageProvider()
        try await store.set("hello", for: key)
        try await store.remove(key)
        #expect(try await store.get(key) == nil)
    }

    // storage.remove-missing-ok
    @Test func removingMissingKeySucceeds() async throws {
        let store = MockStorageProvider()
        try await store.remove(key)
        #expect(store.storage.isEmpty)
    }

    // storage.clear-empties
    @Test func clearEmptiesAllStorage() async throws {
        let store = MockStorageProvider()
        try await store.set("a", for: StorageKey<String>(identifier: "key1"))
        try await store.set("b", for: StorageKey<String>(identifier: "key2"))
        try await store.clear()
        #expect(store.storage.isEmpty)
    }

    @Test func keyIdentityIsTheIdentifier() async throws {
        let store = MockStorageProvider()
        try await store.set("v", for: key)
        let sameIdentifier = StorageKey<String>(identifier: "test-key", defaultValue: "other")
        #expect(sameIdentifier == key)
        #expect(try await store.get(sameIdentifier) == "v")
    }
}
