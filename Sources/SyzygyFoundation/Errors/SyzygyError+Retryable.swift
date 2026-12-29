public extension SyzygyErrorCode {
    /// True only for `timeout`, `networkUnavailable`, `serverError` and `server_error_500` to
    /// `server_error_599`.
    var isRetryable: Bool {
        self == .timeout || self == .serverError || self == .networkUnavailable || isNumberedServerError
    }

    private var isNumberedServerError: Bool {
        let prefix = "server_error_"
        guard rawValue.hasPrefix(prefix) else { return false }
        let status = rawValue.dropFirst(prefix.count)
        return status.utf8.count == 3 && status.utf8.first == UInt8(ascii: "5")
            && status.utf8.allSatisfy { (UInt8(ascii: "0")...UInt8(ascii: "9")).contains($0) }
    }
}

public extension SyzygyError {
    /// Whether trying again may succeed, worked out from `code`.
    var isRetryable: Bool { code.isRetryable }
}
