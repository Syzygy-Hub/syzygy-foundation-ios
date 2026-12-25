/// A `TimeProvider` backed by the device's wall clock.
public struct SystemTimeProvider: TimeProvider {
    /// Creates a system time provider.
    public init() {}

    public func now() -> SyzygyTimestamp { .now() }

    /// The time elapsed from `timestamp` to now. Negative when `timestamp` is in the future.
    public func since(_ timestamp: SyzygyTimestamp) -> SyzygyDuration {
        .milliseconds(now().millisecondsSinceEpoch - timestamp.millisecondsSinceEpoch)
    }
}
