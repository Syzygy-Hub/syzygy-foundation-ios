import Testing
import SyzygyFoundation

struct RetryableTests {
    @Test func retryableCodes() {
        for code: SyzygyErrorCode in [.timeout, .serverError, .networkUnavailable] {
            #expect(code.isRetryable)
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
