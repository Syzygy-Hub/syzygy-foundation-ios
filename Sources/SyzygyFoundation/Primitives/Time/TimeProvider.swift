/// Protocol for time abstraction. `SystemTimeProvider` is the wall-clock implementation.
public protocol TimeProvider: Sendable {
    func now() -> SyzygyTimestamp
    func since(_ timestamp: SyzygyTimestamp) -> SyzygyDuration
}
