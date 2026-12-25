import Foundation

/// A message received from a WebSocket connection.
public enum WebSocketMessage: Equatable, Sendable {
    /// A UTF-8 text message.
    case text(String)
    /// A binary data message.
    case data(Data)
}
