/// Errors raised when a stored value cannot be converted.
public enum SyzygyStorageError: SyzygyError {
    /// A stored value could not be decoded as the key's type.
    case decodingFailed(underlying: (any Error)?)
    /// A value could not be encoded for storage.
    case encodingFailed(underlying: (any Error)?)

    /// The stable error code.
    public var code: SyzygyErrorCode {
        switch self {
        case .decodingFailed: return .decodingFailed
        case .encodingFailed: return .encodingFailed
        }
    }

    public var message: String {
        switch self {
        case .decodingFailed: return "The stored value could not be decoded."
        case .encodingFailed: return "The value could not be encoded for storage."
        }
    }

    public var severity: SyzygyErrorSeverity { .error }

    public var underlyingError: (any Error)? {
        switch self {
        case .decodingFailed(let error), .encodingFailed(let error): return error
        }
    }
}
