import Foundation
import SyzygyFoundation

/// An in-memory WebSocket provider that records sent messages and lets a test
/// deliver incoming ones.
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
public actor MockWebSocketProvider: WebSocketProvider {
    /// The current connection state.
    public private(set) var connectionState: WebSocketConnectionState = .disconnected {
        didSet {
            guard connectionState != oldValue else { return }
            for continuation in stateContinuations.values { continuation.yield(connectionState) }
        }
    }
    /// Every message sent while connected, in order.
    public private(set) var sentMessages: [WebSocketMessage] = []
    /// The URLs passed to successful `connect(to:)` calls.
    public private(set) var connectedURLs: [URL] = []

    private var connectError: (any Error)?
    private var isDisposed = false
    private var messageContinuations: [UUID: AsyncStream<WebSocketMessage>.Continuation] = [:]
    private var stateContinuations: [UUID: AsyncStream<WebSocketConnectionState>.Continuation] = [:]

    public init() {}

    /// Makes later `connect(to:)` calls throw `error`; pass `nil` to succeed again.
    public func failConnections(with error: (any Error)?) {
        connectError = error
    }

    /// Delivers a message to every `messages()` stream. Ignored when not connected.
    public func receive(_ message: WebSocketMessage) {
        guard connectionState == .connected else { return }
        for continuation in messageContinuations.values { continuation.yield(message) }
    }

    public func connectionStates() -> AsyncStream<WebSocketConnectionState> {
        let (stream, continuation) = AsyncStream<WebSocketConnectionState>.makeStream()
        continuation.yield(connectionState)
        guard !isDisposed else {
            continuation.finish()
            return stream
        }
        let id = UUID()
        stateContinuations[id] = continuation
        continuation.onTermination = { [weak self] _ in
            Task { await self?.removeStateContinuation(id) }
        }
        return stream
    }

    public func connect(to url: URL) throws {
        guard !isDisposed else { throw WebSocketError.notConnected }
        connectionState = .connecting
        if let connectError {
            connectionState = .disconnected
            throw connectError
        }
        connectedURLs.append(url)
        connectionState = .connected
    }

    public func send(text: String) throws {
        try record(.text(text))
    }

    public func send(data: Data) throws {
        try record(.data(data))
    }

    public func messages() -> AsyncStream<WebSocketMessage> {
        let (stream, continuation) = AsyncStream<WebSocketMessage>.makeStream()
        guard !isDisposed else {
            continuation.finish()
            return stream
        }
        let id = UUID()
        messageContinuations[id] = continuation
        continuation.onTermination = { [weak self] _ in
            Task { await self?.removeMessageContinuation(id) }
        }
        return stream
    }

    public func disconnect() {
        connectionState = .disconnected
    }

    public func dispose() {
        disconnect()
        isDisposed = true
        for continuation in messageContinuations.values { continuation.finish() }
        messageContinuations = [:]
        for continuation in stateContinuations.values { continuation.finish() }
        stateContinuations = [:]
    }

    private func record(_ message: WebSocketMessage) throws {
        guard connectionState == .connected else { throw WebSocketError.notConnected }
        sentMessages.append(message)
    }

    private func removeMessageContinuation(_ id: UUID) {
        messageContinuations[id] = nil
    }

    private func removeStateContinuation(_ id: UUID) {
        stateContinuations[id] = nil
    }
}
