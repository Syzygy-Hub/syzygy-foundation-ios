# Changelog

All notable changes to `syzygy-foundation-ios` are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [Unreleased]

## [3.5.7] - 2026-12-31

### Changed
- Minimum iOS raised from 16 to 17. iOS 16 apps must stay on 3.5.0.

### Added
- `LoadState<T>` — `loading`, `loaded`, `empty` and `failed` screen state that keeps the last value during a refresh.
- `appendPage(current:next:)` — joins the next page onto a `LoadState<Page<T>>`.
- `isRetryable` on `SyzygyErrorCode` and `SyzygyError`: `timeout`, `network_unavailable`, `server_error` and `server_error_500` to `server_error_599`.
- `DateFormatting` contract and `SyzygyDateStyle`.
- `TimestampingLogger`: `debug`, `info`, `warning`, `error` and `critical` use its clock, also through `any LoggerProtocol`.

## [3.5.0] - 2026-12-25

### Added
- `AnalyticsValue` — string, integer, decimal, boolean, list or object, used for event properties and identify traits.
- WebSocket contract: `WebSocketProvider`, `WebSocketConnectionState`, `WebSocketMessage`, `WebSocketError`, with `connectionStates()` to observe state, `dispose()`, and a `binaryMessages()` convenience. Message and state streams finish only on `dispose()`.
- `SystemTimeProvider`.
- `SyzygyStorageError` (`decoding_failed`, `encoding_failed`).
- `MockWebSocketProvider` in `SyzygyFoundationTesting`.

### Changed
- **Breaking:** `StorageProvider` is `async throws`; `StorageKey<T>` requires `T: Codable & Sendable`.
- **Breaking:** analytics properties and traits are `[String: AnalyticsValue]`.
- **Breaking:** `ValidationRule` has an associated `Value` type.
- **Breaking:** `SyzygyID` and `SyzygyErrorCode` encode as plain strings.
- **Breaking:** `SyzygyFoundationError` conforms to `SyzygyError`.
- **Breaking:** `MockStorageProvider.storage` is `[String: String]` of encoded JSON.
- `refresh()` documented as the canonical refresh method, `refreshToken()` as its `Bool` convenience.

### Fixed
- Manifest, `SyzygyVersion.current` and README report 3.5.0; a test now checks the constant against `syzygy.yml`.
- `MockStorageProvider` returns the key's `defaultValue` for a missing key, and reports corrupt or unencodable values instead of hiding them.
- README snippets compile against the current API.

### Migration from 3.0.0

1. **Storage calls are asynchronous and can fail.**
   ```swift
   // Before
   storage.set(5, for: key)
   let value = storage.get(key)
   // After
   try await storage.set(5, for: key)
   let value = try await storage.get(key)
   ```
2. **Storage conformances** must be `async throws`, return `key.defaultValue` for a missing key, and throw `SyzygyStorageError` on conversion failure.
   ```swift
   // Before
   func get<T: Codable & Sendable>(_ key: StorageKey<T>) -> T?
   func remove<T: Sendable>(_ key: StorageKey<T>)
   // After
   func get<T: Codable & Sendable>(_ key: StorageKey<T>) async throws -> T?
   func remove<T: Codable & Sendable>(_ key: StorageKey<T>) async throws
   ```
3. **Analytics values are typed.** Literals convert automatically; wrap variables.
   ```swift
   // Before
   func identify(userId: String, traits: [String: String])
   analytics.identify(userId: id, traits: ["plan": plan])
   let properties: [String: String] = event.properties
   // After
   func identify(userId: String, traits: [String: AnalyticsValue])
   analytics.identify(userId: id, traits: ["plan": .string(plan)])
   let properties: [String: AnalyticsValue] = event.properties
   // An existing dictionary: strings.mapValues { AnalyticsValue.string($0) }
   ```
4. **Validation rules are typed.** Use `any ValidationRule<String>` instead of `any ValidationRule`.
   ```swift
   // Before
   func validate<T>(_ value: T) -> ValidationResult
   // After (Value == String)
   func validate(_ value: String) -> ValidationResult
   ```
5. **IDs and error codes encode as strings.** Data persisted by 3.0.0 in the old shape will not decode; convert it first.
   ```text
   Before: {"rawValue":"abc"}
   After:  "abc"
   ```
6. **`SyzygyFoundationError` conforms to `SyzygyError`.** A `catch` for `any SyzygyError` now also matches it, so order specific catches first.
   ```swift
   // Before
   let text = error.errorDescription
   // After (errorDescription still works)
   let text = error.message
   ```
7. **Mock storage holds strings.**
   ```swift
   // Before
   let raw: Any? = mock.storage["key"]
   // After
   let raw: String? = mock.storage["key"]
   ```
8. **WebSocket types moved to Foundation.** Remove local declarations of `WebSocketProvider` and related types; conformances add `connectionStates()` and `dispose() async`, and no longer finish `messages()` streams on `disconnect()`.
   ```swift
   // Before: the loop ended on disconnect()
   // After: it ends on dispose(); cancel the consuming task to stop earlier
   for await message in await socket.messages() { handle(message) }
   ```

## [3.0.0] - 2026-10-01

### Changed
- CI migrated from inline workflow to Syzygy-Hub reusable workflow (`ios-ci.yml`)

---

## [2.0.0] - 2026-09-29

### Added
- `dispose()` added to `NetworkClientProtocol` — signals that the client should cancel in-flight requests and release resources; `MockNetworkClient` updated with a no-op conformance. **Breaking change.**
- `dispose()` added to `ConnectivityProvider` — signals that the provider should cancel its underlying `NWPathMonitor` and release resources; `MockConnectivityProvider` updated with a no-op conformance. **Breaking change.**
- `canUseBiometric() -> Bool` and `authenticateWithBiometric(reason:) async -> Bool` added to `AuthProvider` — expose biometric availability and authentication; `MockAuthProvider` updated with configurable stub conformances (default `false`). **Breaking change.**
- `refreshToken() async -> Bool` added to `AuthProvider` — silent background token refresh without user interaction; `MockAuthProvider` updated with configurable `refreshTokenResult` (default `false`). **Breaking change.**
- `SyzygyFoundationError` — new typed error enum (`Sendable`, `LocalizedError`) with six cases: `.network(underlying:)`, `.authentication(underlying:)`, `.notFound`, `.timeout`, `.cancelled`, `.unknown(underlying:)`. **Breaking change.**
- `ContractV2Tests` — new test suite covering `dispose()` on mocks, all new `AuthProvider` methods, and all six `SyzygyFoundationError` cases.

### Fixed
- Release workflow: `contents: write` and `id-token: write` permissions added (merged from `fix/release-permissions`).

### Breaking Changes Summary
The following protocol requirements are new in v2.0.0. Any concrete conformance that does not implement them will fail to compile:
- `NetworkClientProtocol.dispose()`
- `ConnectivityProvider.dispose()`
- `AuthProvider.canUseBiometric() -> Bool`
- `AuthProvider.authenticateWithBiometric(reason:) async -> Bool`
- `AuthProvider.refreshToken() async -> Bool`

---

## [1.2.0] - 2026-09-18

### Changed
- CI: aligned Node version to 20 across all workflow jobs
- CI: modernised runner and release workflow tooling
- Tests: updated SyzygyVersionTests to track current release version

---

## [1.1.0] — 2026-09-03

### Changed
- Ecosystem repositioned as AI-enabled cross-platform engineering framework for mobile, web and enterprise
- CI workflow refactored — inline release job removed, release now handled by org-level tag-push workflow
- Lint configuration migrated to `Syzygy-Hub/.github/engineering/tooling/`
- Lint step reordered to run before build and test
- CI runner updated from `macos-15` to `macos-latest`
- README updated with ecosystem architecture, shared contracts documentation, and release process

### Added
- `syzygy.yml` confirmed as canonical version source of truth
- Shared contracts section documenting `NetworkClientProtocol`, `AuthProvider`, `StorageProvider`, `LoggerProtocol`

---

## [1.0.2] - 2026-08-07

### Changed

#### CI
- Removed `Ensure Syzygy labels exist` self-healing step from build job — Syzygy-specific label management has been retired org-wide; GitHub default labels are used instead

#### Source
- `SyzygyVersion.current` bumped to `1.0.2` to stay in sync with the release version

---

## [1.0.1] - 2026-08-07

### Changed

#### CI
- Release job rewritten: no longer uses `pull_request_target` + label-based trigger; now fires on `push` to `main` where commit message starts with `release:`
- Release job now uses `GITHUB_TOKEN` + `gh release create` with `permissions: contents: write`; removed manual `git remote set-url` + `git tag` + `git push` approach
- Checkout in release job now pins to `merge_commit_sha` to ensure correct ref is tagged
- Build job now runs on `push` to all branches and `pull_request` to `main`; removed `pull_request_target` trigger
- `Install SwiftLint` step added before SwiftLint lint step
- Self-healing label step retained in build job
- `.gitignore` updated: `.DS_Store`, `.github/.DS_Store`, `**/.DS_Store` entries added

---

## [1.0.0] - 2026-08-06

### Added

#### Primitives
- `SyzygyID<T>` — phantom-typed UUID-backed identifier; `Comparable`, `Codable`, `Sendable`; `generate()` factory
- `Page<T>` — generic paginated result with `hasNextPage`, `hasPreviousPage`, `isEmpty`, `totalPages`; `Equatable where T: Equatable`, `Codable where T: Codable`, `Sendable where T: Sendable`
- `PaginationRequest` — page number, page size, and optional cursor; defaults to page 1, size 20
- `SyzygyTimestamp` — millisecond-precision Unix-epoch instant; `Comparable`, `Codable`, `Sendable`; `now()` factory
- `SyzygyDuration` — typed duration with `.seconds(_:)`, `.minutes(_:)`, `.hours(_:)` factory methods; `Comparable`, `Codable`
- `TimeProvider` — protocol for injectable clock abstraction; `now()` required method
- `ValidationResult` — `.valid` / `.invalid(messages:)` result enum; `isValid` computed property
- `ValidationRule` — generic single-method validation protocol

#### Contracts — Network
- `NetworkMethod` — `get`, `post`, `put`, `patch`, `delete`, `head` enum
- `NetworkRequest` — typed HTTP request value type; default timeout 30 s; `Sendable`
- `NetworkResponse` — typed HTTP response; `isSuccess`, `isClientError`, `isServerError` computed properties; `Sendable`
- `NetworkClientProtocol` — `async throws` network execution contract

#### Contracts — Storage
- `StorageKey<T>` — phantom-typed string key with optional `defaultValue`
- `StorageProvider` — `get`/`set`/`remove`/`clear` storage contract

#### Contracts — Auth
- `AuthToken` — access token, optional refresh token, optional expiry; `isExpired` computed property; `Sendable`
- `AuthState` — `.unauthenticated`, `.authenticated(authToken:)`, `.expired(authToken:)`, `.refreshing` enum; `isAuthenticated`, `token` helpers; `Sendable`
- `AuthProvider` — `AnyPublisher<AuthState, Never>` state + `authenticate`, `refresh`, `signOut` contract

#### Contracts — Analytics
- `AnalyticsEvent` — `name`, `[String: String]` properties, `SyzygyTimestamp` timestamp; `Sendable`
- `AnalyticsProvider` — `track`, `identify(userId:traits:)`, `reset` contract

#### Contracts — Logging
- `LogLevel` — `.debug`, `.info`, `.warning`, `.error`, `.critical` enum; `Comparable`
- `LogEntry` — structured entry with level, message, timestamp, metadata, optional error; `Equatable` excludes `error`; `Sendable`
- `LoggerProtocol` — `log(_:)` abstract method + `debug`, `info`, `warning`, `error`, `critical` extension convenience methods

#### Contracts — Connectivity
- `ConnectivityState` — `.connected`, `.disconnected`, `.unknown` enum; `Sendable`
- `ConnectivityProvider` — `AnyPublisher<ConnectivityState, Never>` state + `isConnected` snapshot

#### Shared Types
- `SyzygyEnvironment` — `.debug`, `.staging`, `.production` enum; `isDebug`, `isProduction` helpers
- `SyzygyConfiguration` — top-level app configuration protocol
- `SyzygyBuildInfo` — consumer-injected app metadata; `Sendable`
- `SyzygyVersion` — semantic version with `Comparable` and `CustomStringConvertible`; `current` is `1.0.0`

#### Errors
- `SyzygyErrorSeverity` — `.info`, `.warning`, `.error`, `.critical` enum
- `SyzygyErrorCode` — extensible string-backed code; predefined: `unknown`, `cancelled`, `timeout`, `unauthenticated`, `forbidden`, `notFound`, `serverError`, `networkUnavailable`, `decodingFailed`, `encodingFailed`
- `SyzygyError` — base error protocol extending `LocalizedError` and `Sendable`; `errorDescription` returns `message`

#### Testing Support (`SyzygyFoundationTesting` — test targets only)
- `MockLogger` — records all `LogEntry` instances; `entries(for:)` filter by `LogLevel`; `clear()`
- `MockConnectivityProvider` — settable `ConnectivityState` via Combine passthrough subject
- `MockAuthProvider` — settable `AuthState`; call counters; configurable `refreshResult`
- `MockStorageProvider` — in-memory dictionary backing store
- `MockNetworkClient` — FIFO response queue; `recordedRequests` list; configurable `error`
- `SpyAnalyticsProvider` — records `trackedEvents`, `identifiedUsers`, `resetCallCount`; `events(named:)` filter
- `FixtureProvider` — protocol + conformances on `SyzygyID`, `AuthToken`, `NetworkRequest`, `NetworkResponse`, `AnalyticsEvent`, `LogEntry`, `SyzygyVersion`
- `FixedTimeProvider` — deterministic `TimeProvider` with mutable `fixedTime`

#### Repository
- `syzygy.yml` manifest added

### Changed
- CI lint config source updated: `swiftlint --config` now fetches from `Syzygy-Hub/.github/main/engineering/tooling/ios/.swiftlint.yml`
- CI coverage step added: `--enable-code-coverage` flag + `llvm-cov report` summary written to `GITHUB_STEP_SUMMARY`
- README rewritten to Syzygy engineering standard

[Unreleased]: https://github.com/Syzygy-Hub/syzygy-foundation-ios/compare/3.5.7...HEAD
[3.5.7]: https://github.com/Syzygy-Hub/syzygy-foundation-ios/compare/3.5.0...3.5.7
[3.5.0]: https://github.com/Syzygy-Hub/syzygy-foundation-ios/compare/3.0.0...3.5.0
[3.0.0]: https://github.com/Syzygy-Hub/syzygy-foundation-ios/compare/2.0.0...3.0.0
[2.0.0]: https://github.com/Syzygy-Hub/syzygy-foundation-ios/compare/1.2.0...2.0.0
[1.2.0]: https://github.com/Syzygy-Hub/syzygy-foundation-ios/compare/1.1.0...1.2.0
[1.1.0]: https://github.com/Syzygy-Hub/syzygy-foundation-ios/compare/1.0.2...1.1.0
[1.0.2]: https://github.com/Syzygy-Hub/syzygy-foundation-ios/compare/1.0.1...1.0.2
[1.0.1]: https://github.com/Syzygy-Hub/syzygy-foundation-ios/compare/1.0.0...1.0.1
[1.0.0]: https://github.com/Syzygy-Hub/syzygy-foundation-ios/releases/tag/1.0.0
