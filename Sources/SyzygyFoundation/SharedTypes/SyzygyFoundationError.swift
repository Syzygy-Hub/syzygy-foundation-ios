import Foundation

/// A typed error model for the SyzygyFoundation layer.
///
/// Use `SyzygyFoundationError` as the concrete error type when throwing from
/// Foundation-level code. Callers can switch exhaustively over the cases or
/// inspect the `underlyingError` for lower-level details.
public enum SyzygyFoundationError: SyzygyError {
    /// A network-level failure (e.g. no connection, TLS error, timeout from the
    /// transport layer). Attach the originating error via `underlying` when available.
    case network(underlying: (any Error)?)

    /// An authentication failure (e.g. invalid token, biometric rejection).
    case authentication(underlying: (any Error)?)

    /// The requested resource could not be found (HTTP 404 equivalent).
    case notFound

    /// The operation exceeded its deadline.
    case timeout

    /// The operation was cancelled before it could complete.
    case cancelled

    /// An error that does not fit any of the above categories.
    case unknown(underlying: (any Error)?)
}

// MARK: - SyzygyError

extension SyzygyFoundationError {
    /// The stable code for this case.
    public var code: SyzygyErrorCode {
        switch self {
        case .network: return .networkUnavailable
        case .authentication: return .unauthenticated
        case .notFound: return .notFound
        case .timeout: return .timeout
        case .cancelled: return .cancelled
        case .unknown: return .unknown
        }
    }

    /// `.info` for `.cancelled`, otherwise `.error`.
    public var severity: SyzygyErrorSeverity {
        if case .cancelled = self { return .info }
        return .error
    }

    /// The attached lower-level error, if any.
    public var underlyingError: (any Error)? {
        switch self {
        case .network(let error), .authentication(let error), .unknown(let error): return error
        case .notFound, .timeout, .cancelled: return nil
        }
    }

    /// A human-readable description, including the underlying error when present.
    public var message: String {
        switch self {
        case .network(let error):
            if let error { return "Network error: \(error.localizedDescription)" }
            return "A network error occurred."
        case .authentication(let error):
            if let error { return "Authentication error: \(error.localizedDescription)" }
            return "An authentication error occurred."
        case .notFound:
            return "The requested resource was not found."
        case .timeout:
            return "The operation timed out."
        case .cancelled:
            return "The operation was cancelled."
        case .unknown(let error):
            if let error { return "An unknown error occurred: \(error.localizedDescription)" }
            return "An unknown error occurred."
        }
    }
}
