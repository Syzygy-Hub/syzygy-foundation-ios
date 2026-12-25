/// The connection state of a WebSocket.
public enum WebSocketConnectionState: Equatable, Sendable {
    /// Not connected.
    case disconnected
    /// Connection is being established.
    case connecting
    /// Connection is active.
    case connected
}
