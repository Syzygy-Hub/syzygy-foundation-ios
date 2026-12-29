[![iOS](https://img.shields.io/badge/iOS-Swift-7F77DD?style=flat)](https://developer.apple.com/ios/) [![Swift](https://img.shields.io/badge/Swift-6.0-1D9E75?logo=swift&logoColor=white&style=flat)](https://swift.org) [![CI](https://img.shields.io/github/actions/workflow/status/Syzygy-Hub/syzygy-foundation-ios/ci.yml?label=ci&style=flat)](https://github.com/Syzygy-Hub/syzygy-foundation-ios/actions/workflows/ci.yml) [![Version](https://img.shields.io/badge/version-3.5.7-D85A30?style=flat)](https://github.com/Syzygy-Hub/syzygy-foundation-ios/releases) [![License](https://img.shields.io/badge/License-MIT-green?style=flat)](LICENSE)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Syzygy-Hub/.github/main/brand/assets/banners/syzygy-banner-dark-1200.png">
  <img src="https://raw.githubusercontent.com/Syzygy-Hub/.github/main/brand/assets/banners/syzygy-banner-light-1200.png" alt="Syzygy" width="600">
</picture>

# syzygy-foundation-ios

The root layer of the Syzygy ecosystem — providing SharedTypes, base protocols, and shared contracts that every peer layer builds on.

## About

syzygy-foundation-ios is the base layer that every other Syzygy iOS library depends on. It defines the protocols that Services implements, the value types that UI and Core consume, and the error types the whole stack shares. Nothing in Foundation has behaviour beyond property storage — no network calls, no platform APIs, no business logic. Swap any implementation in Services or Core by conforming to these contracts; Foundation never needs to change.

### Role in the Syzygy Ecosystem

`syzygy-foundation-ios` is the root layer — the only dependency shared by all peer layers. It depends on nothing. Every peer layer (UI, Core, Services, AI) depends on Foundation and nothing else.

Full ecosystem architecture: [ecosystem-fragment.md](https://github.com/Syzygy-Hub/.github/blob/main/docs/ecosystem-fragment.md)

### Shared Contracts

Foundation defines the shared contracts that all peer layers consume. These contracts are the abstraction layer that allows UI, Core, Services and AI to each depend on Foundation without depending on each other.

- **`NetworkClientProtocol`** — abstracts HTTP networking so any peer layer can make network requests without depending on a concrete implementation. `syzygy-services-ios` provides `URLSessionNetworkClient`.
- **`AuthProvider`** — abstracts authentication and token management. `syzygy-services-ios` provides `SyzygyAuthProvider`.
- **`StorageProvider`** — abstracts local persistence. `syzygy-services-ios` provides `KeychainStorageProvider` and `UserDefaultsStorageProvider`.
- **`WebSocketProvider`** — abstracts WebSocket connections. `syzygy-services-ios` provides `URLSessionWebSocketProvider`.
- **`ConnectivityProvider`** — abstracts the online/offline state. `syzygy-services-ios` implements it.
- **`LoggerProtocol`** — abstracts logging so all peer layers can log without depending on a specific logging framework.

## Platforms

| Platform | Min Version | Package Manager | Status |
|---|---|---|---|
| iOS | 16.0+ | SPM | ✅ Supported |

## Requirements

- iOS 16.0+
- Swift 6.0+
- Xcode 16+

## Installation

```swift
// In Package.swift
.package(url: "https://github.com/Syzygy-Hub/syzygy-foundation-ios", from: "3.5.7")

// Add to your target dependencies
.product(name: "SyzygyFoundation", package: "syzygy-foundation-ios")

// For test targets only
.product(name: "SyzygyFoundationTesting", package: "syzygy-foundation-ios")
```

## Architecture

SyzygyFoundation exposes two targets:

- **SyzygyFoundation** — runtime contracts and primitives. Import in your app and library targets.
- **SyzygyFoundationTesting** — test support (mocks, spies, fixtures). Import in test targets only.

**Depends on:** nothing

**Used by:** syzygy-ui-ios, syzygy-core-ios, syzygy-services-ios, syzygy-ai-ios

For the full ecosystem architecture see [syzygy-ecosystem.md](https://github.com/Syzygy-Hub/.github/blob/main/engineering/architecture/syzygy-ecosystem.md).

## API

### Primitives

- `SyzygyID<T>` — phantom-typed UUID-backed identifier preventing accidental ID mixing
- `Page<T>` / `PaginationRequest` — paginated data structures
- `SyzygyTimestamp` / `SyzygyDuration` / `TimeProvider` — cross-platform time primitives
- `SystemTimeProvider` — wall-clock `TimeProvider`
- `ValidationResult` / `ValidationRule<Value>` — typed validation contract and result type
- `LoadState<T>` — screen state: `loading`, `loaded`, `empty` or `failed`; a refresh or failure keeps the last value. Two failed states are equal when the error `code` and `message` and the previous values are equal
- `appendPage(current:next:)` — joins the next `Page<T>` onto a `LoadState<Page<T>>`; a repeated, old or skipped page number leaves it unchanged
- `DateFormatting` / `SyzygyDateStyle` — date formatting contract (`short`, `medium`, `time`, `relative`); Foundation ships no implementation

### Contracts

**DateFormatting**

`SyzygyDateStyle` is `short`, `medium`, `time` or `relative`; `now` is used by `relative` only. Foundation ships no implementation.

```swift
import SyzygyFoundation

func label(for created: SyzygyTimestamp, using formatter: any DateFormatting) -> String {
    formatter.format(timestamp: created, style: .relative, now: .now())
}
```

**NetworkClientProtocol**

```swift
import SyzygyFoundation

func load(using client: any NetworkClientProtocol) async throws -> NetworkResponse {
    let request = NetworkRequest(url: "https://example.com", method: .get)
    let response = try await client.execute(request)
    client.dispose()
    return response
}
```

**AuthProvider**

```swift
import Combine
import SyzygyFoundation

func observeAuth(_ auth: any AuthProvider) -> AnyCancellable {
    // `state` is the synchronous read; `statePublisher` emits the current value, then every change.
    print(auth.state.isAuthenticated)
    return auth.statePublisher.sink { state in
        print(state.isAuthenticated)
    }
}

func useAuth(_ auth: any AuthProvider) async throws {
    auth.authenticate(token: AuthToken(accessToken: "access", refreshToken: "refresh"))

    // `refresh()` is the canonical method: it returns the new token or throws.
    let token: AuthToken = try await auth.refresh()

    // `refreshToken()` is the Bool convenience for background use.
    let refreshed: Bool = await auth.refreshToken()

    if auth.canUseBiometric() {
        let passed = await auth.authenticateWithBiometric(reason: "Unlock your account")
        print(passed)
    }
    print(token.isExpired, refreshed)
    auth.signOut()
}
```

In an `async` context you can also iterate `for await state in auth.statePublisher.values`.

**ConnectivityProvider**

```swift
import Combine
import SyzygyFoundation

func observeConnectivity(_ connectivity: any ConnectivityProvider) -> AnyCancellable {
    print(connectivity.state, connectivity.isConnected)
    return connectivity.statePublisher.sink { state in
        print(state.isConnected)
    }
}
// Call `dispose()` when the provider is no longer needed.
```

**StorageProvider**

Every operation is `async throws`. `StorageKey<T: Codable & Sendable>` converts through `Codable`.

```swift
import SyzygyFoundation

let launchCount = StorageKey<Int>(identifier: "launch_count", defaultValue: 0)

func recordLaunch(in storage: any StorageProvider) async throws {
    let count = try await storage.get(launchCount) ?? 0
    try await storage.set(count + 1, for: launchCount)
}

func reset(_ storage: any StorageProvider) async throws {
    try await storage.remove(launchCount) // succeeds even when nothing is stored
    try await storage.clear()
}
```

`get` returns the stored value, else the key's `defaultValue`, else `nil`. A stored value that cannot be decoded throws `SyzygyStorageError.decodingFailed` (code `decoding_failed`).

**LoggerProtocol**

```swift
import SyzygyFoundation

func report(to logger: any LoggerProtocol) {
    logger.log(LogEntry(level: .info, message: "Started", timestamp: .now()))
    logger.warning("Low disk space", metadata: ["free": "1GB"])
    // Also: debug, info, error, critical
}
```

`debug`, `info`, `warning`, `error` and `critical` stamp entries from the system clock. A logger with its own clock conforms to `TimestampingLogger`, and they then use it, also through `any LoggerProtocol`.

**AnalyticsProvider**

Event properties and user traits are `[String: AnalyticsValue]`: string, integer, decimal, boolean, list or object.

```swift
import SyzygyFoundation

func track(with analytics: any AnalyticsProvider, plan: String) {
    analytics.track(AnalyticsEvent(name: "checkout", properties: [
        "total": 9.99,
        "items": 2,
        "tags": ["new", "sale"],
        "coupon": ["code": "WELCOME", "applied": true]
    ]))
    analytics.identify(userId: "user-123", traits: ["plan": .string(plan), "seats": 3])
    analytics.reset()
}
```

**WebSocketProvider**

`disconnect()` must not trigger an automatic reconnect. `messages()` and `connectionStates()` streams stay open across `disconnect()` and finish only on `dispose()`, which releases every resource. Sending while not connected, or connecting after `dispose()`, throws `WebSocketError.notConnected` (code `network_unavailable`).

```swift
import Foundation
import SyzygyFoundation

func chat(over socket: any WebSocketProvider, url: URL) async throws {
    let states = await socket.connectionStates() // current state, then every change
    let watcher = Task {
        for await state in states { print(state) }
    }

    try await socket.connect(to: url)
    let messages = await socket.messages()
    try await socket.send(text: "hello")
    try await socket.send(data: Data([0x01]))

    for await message in messages {
        switch message {
        case .text(let text): print(text)
        case .data(let data): print(data.count)
        }
        break
    }

    await socket.disconnect()
    await socket.dispose()
    await watcher.value
}
```

### Shared Types

- `SyzygyEnvironment` — debug / staging / production
- `SyzygyConfiguration` — app configuration contract
- `SyzygyBuildInfo` — consumer-injected build metadata
- `SyzygyVersion` — semantic version with comparison support

### Errors

**SyzygyFoundationError**

A typed error model for Foundation-level failures. Conforms to `SyzygyError`, so every case has a `code`, `message`, `severity` and `underlyingError`. `.cancelled` has severity `info`; every other case is `error`.

```swift
import SyzygyFoundation

func describe(_ error: SyzygyFoundationError) -> String {
    switch error {
    case .network, .authentication, .unknown:
        return "\(error.code.rawValue): \(error.message) \(String(describing: error.underlyingError))"
    case .notFound, .timeout, .cancelled:
        return "\(error.code.rawValue) (\(error.severity))"
    }
}
```

| Case | Code | When to use |
|---|---|---|
| `.network(underlying:)` | `network_unavailable` | Transport-level failures (no connection, TLS, timeout) |
| `.authentication(underlying:)` | `unauthenticated` | Token invalid, biometric rejected |
| `.notFound` | `not_found` | Resource absent (HTTP 404 equivalent) |
| `.timeout` | `timeout` | Operation exceeded its deadline |
| `.cancelled` | `cancelled` | Operation cancelled before completion |
| `.unknown(underlying:)` | `unknown` | Anything that doesn't fit the above |

**Error building blocks**

- `SyzygyError` — base error protocol
- `SyzygyErrorCode` — typed, extensible error codes (encodes as a plain string)
- `isRetryable` — on a code or an error; true only for `timeout`, `network_unavailable`, `server_error` and every `server_error_5NN` (500 to 599)
- `SyzygyErrorSeverity` — error severity levels
- `SyzygyStorageError`, `WebSocketError` — contract errors, both conforming to `SyzygyError`

### Testing Support

Import `SyzygyFoundationTesting` in test targets only.

- `MockLogger`, `MockConnectivityProvider`, `MockAuthProvider`, `MockStorageProvider`, `MockNetworkClient`, `MockWebSocketProvider`
- `SpyAnalyticsProvider`
- `FixtureProvider`, `FixedTimeProvider`

## Usage

### Implementing a contract

```swift
import Foundation
import SyzygyFoundation

final class URLSessionNetworkClient: NetworkClientProtocol {
    func execute(_ request: NetworkRequest) async throws -> NetworkResponse {
        guard let url = URL(string: request.url) else {
            throw SyzygyFoundationError.unknown(underlying: URLError(.badURL))
        }
        var urlRequest = URLRequest(url: url, timeoutInterval: request.timeoutSeconds)
        urlRequest.httpMethod = request.method.rawValue
        urlRequest.httpBody = request.body
        request.headers.forEach { urlRequest.setValue($1, forHTTPHeaderField: $0) }
        let (data, response) = try await URLSession.shared.data(for: urlRequest)
        guard let http = response as? HTTPURLResponse else {
            throw SyzygyFoundationError.network(underlying: nil)
        }
        return NetworkResponse(statusCode: http.statusCode, data: data, headers: [:])
    }

    func dispose() {}
}
```

### Using a primitive

```swift
import SyzygyFoundation

struct User { let id: SyzygyID<User>; let name: String }
struct Post { let id: SyzygyID<Post>; let title: String }

let userId = SyzygyID<User>.generate()
let postId = SyzygyID<Post>.generate()
// userId == postId  // compile error — different phantom types
```

### Using test support

```swift
import XCTest
import SyzygyFoundation
import SyzygyFoundationTesting

final class MyServiceTests: XCTestCase {
    func testFetchReturnsData() async throws {
        let client = MockNetworkClient()
        let response = NetworkResponse(statusCode: 200, data: Data(), headers: [:])
        client.responses.append(response)
        let result = try await client.execute(NetworkRequest(url: "https://example.com", method: .get))
        XCTAssertEqual(result.statusCode, 200)
    }
}
```

## Platform Notes

- Async pattern: `async throws`
- `SyzygyError` conforms to `LocalizedError` — `errorDescription` returns `message`
- `ConnectivityProvider`: a contract only; `syzygy-services-ios` detects with `NWPathConnectivityProvider` (`NWPathMonitor`)
- `SyzygyBuildInfo`: inject at app startup from `Bundle.main`

## Contributing

Contributions are welcome. Please follow the [Syzygy engineering standards](https://github.com/Syzygy-Hub/.github/tree/main/engineering/standards) when submitting pull requests.

## Releases

Releases follow the Syzygy tag-push release flow:

1. Create a `release/X.X.X` branch
2. Bump the version in `syzygy.yml`, `Package.swift` (via git tag — SPM uses tags), the README badge, `CHANGELOG.md`, and `Sources/SyzygyFoundation/SharedTypes/SyzygyVersion.swift`
3. Open a PR to `main` and wait for CI to pass
4. Merge the PR
5. Push the tag: `git tag X.X.X` and `git push origin X.X.X`
6. The tag push triggers the org-level release workflow which validates `syzygy.yml` matches the tag, extracts the CHANGELOG entry, and creates the GitHub Release

For the full release standard see the [Syzygy-Hub/.github release standard](https://github.com/Syzygy-Hub/.github/blob/main/engineering/standards/release-standard.md).

### Upgrading from 3.0.0

3.5.0 contains breaking changes. See the migration notes in [CHANGELOG.md](CHANGELOG.md).

## License

MIT. Copyright (c) 2026 [Ayush Kumar Sethi](https://github.com/aks5686). See [LICENSE](LICENSE).
