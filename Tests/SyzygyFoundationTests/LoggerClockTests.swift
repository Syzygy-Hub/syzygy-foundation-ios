import Foundation
import Testing
import SyzygyFoundation

private final class ClockedLogger: TimestampingLogger, @unchecked Sendable {
    private let lock = NSLock()
    private var recorded: [LogEntry] = []
    var entries: [LogEntry] { lock.withLock { recorded } }

    func log(_ entry: LogEntry) { lock.withLock { recorded.append(entry) } }
    func currentTimestamp() -> SyzygyTimestamp { SyzygyTimestamp(millisecondsSinceEpoch: 42) }
}

private struct Failure: Error {}

struct LoggerClockTests {
    @Test func ownClockIsUsedThroughTheExistential() {
        let clocked = ClockedLogger()
        let logger: any LoggerProtocol = clocked
        logger.debug("a")
        logger.info("a", metadata: ["k": "v"])
        logger.warning("a")
        logger.error("a", error: Failure())
        logger.critical("a", error: Failure(), metadata: ["k": "v"])
        #expect(clocked.entries.map(\.level) == [.debug, .info, .warning, .error, .critical])
        #expect(clocked.entries.map(\.timestamp.millisecondsSinceEpoch) == Array(repeating: 42, count: 5))
    }
}
