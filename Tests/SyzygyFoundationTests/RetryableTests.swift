import Testing
import SyzygyFoundation

struct RetryableTests {
    @Test func retryableCodes() {
        for code: SyzygyErrorCode in [.timeout, .serverError, .networkUnavailable] {
            #expect(code.isRetryable)
        }
    }

    @Test func numberedServerErrorsAreRetryable() {
        for code: SyzygyErrorCode in ["server_error_500", "server_error_503", "server_error_599"] {
            #expect(code.isRetryable)
        }
        let others: [SyzygyErrorCode] = [
            "server_error_", "server_error_499", "server_error_600", "server_error_50", "server_error_5000",
            "server_error_5xx", "client_error_500"
        ]
        for code in others {
            #expect(!code.isRetryable)
        }
    }

    @Test func otherCodesAreNotRetryable() {
        let codes: [SyzygyErrorCode] = [
            .unknown, .cancelled, .unauthenticated, .forbidden, .notFound,
            .decodingFailed, .encodingFailed, "custom_code"
        ]
        for code in codes {
            #expect(!code.isRetryable)
        }
    }

    @Test func errorUsesItsCode() {
        let timeout: any SyzygyError = SyzygyFoundationError.timeout
        let notFound: any SyzygyError = SyzygyFoundationError.notFound
        #expect(timeout.isRetryable)
        #expect(!notFound.isRetryable)
    }
}
