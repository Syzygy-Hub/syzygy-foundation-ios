/// Errors produced by a `WebSocketProvider`.
public enum WebSocketError: SyzygyError {
    /// An operation was attempted on a disconnected or disposed socket.
    case notConnected
    /// An unknown message type was received from the underlying transport.
    case unknownMessageType

    /// The stable error code.
    public var code: SyzygyErrorCode {
        switch self {
        case .notConnected: return .networkUnavailable
        case .unknownMessageType: return .unknown
        }
    }

    public var message: String {
        switch self {
        case .notConnected: return "The WebSocket is not connected."
        case .unknownMessageType: return "An unknown WebSocket message type was received."
        }
    }

    public var severity: SyzygyErrorSeverity { .error }

    public var underlyingError: (any Error)? { nil }
}
