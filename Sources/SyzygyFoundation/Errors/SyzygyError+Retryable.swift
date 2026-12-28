public extension SyzygyErrorCode {
    /// True only for `timeout`, `serverError` and `networkUnavailable`.
    var isRetryable: Bool {
        self == .timeout || self == .serverError || self == .networkUnavailable
    }
}

public extension SyzygyError {
    /// Whether trying again may succeed, worked out from `code`.
    var isRetryable: Bool { code.isRetryable }
}
