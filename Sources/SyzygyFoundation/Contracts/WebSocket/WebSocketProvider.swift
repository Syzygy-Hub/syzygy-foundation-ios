import Foundation

/// Contract for a WebSocket connection.
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
public protocol WebSocketProvider: Sendable {
    /// The current connection state.
    var connectionState: WebSocketConnectionState { get async }

    /// Returns a stream that yields the current connection state, then every change.
    /// The stream finishes when the provider is disposed.
    func connectionStates() async -> AsyncStream<WebSocketConnectionState>

    /// Opens a WebSocket connection to the given URL.
    ///
    /// - Throws: When the connection fails, or `WebSocketError.notConnected`
    ///   after `dispose()`.
    func connect(to url: URL) async throws

    /// Sends a UTF-8 text message.
    ///
    /// - Throws: `WebSocketError.notConnected` when not connected.
    func send(text: String) async throws

    /// Sends a binary message.
    ///
    /// - Throws: `WebSocketError.notConnected` when not connected.
    func send(data: Data) async throws

    /// Returns a stream of incoming text and binary messages.
    /// The stream stays open across `disconnect()` and later reconnects, and
    /// finishes only on `dispose()`.
    func messages() async -> AsyncStream<WebSocketMessage>

    /// Closes the connection. Implementations must not reconnect automatically
    /// after this call.
    func disconnect() async

    /// Disconnects and releases every resource. Any later `connect(to:)` fails.
    func dispose() async
}

@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
public extension WebSocketProvider {
    /// Returns the incoming binary messages only, filtered from `messages()`.
    func binaryMessages() async -> AsyncStream<Data> {
        let source = await messages()
        return AsyncStream { continuation in
            let task = Task {
                for await message in source {
                    if case .data(let data) = message { continuation.yield(data) }
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}
