/// How a timestamp is written for display.
public enum SyzygyDateStyle: Equatable, CaseIterable, Sendable {
    /// A compact date.
    case short
    /// A date with an abbreviated month name.
    case medium
    /// The time of day.
    case time
    /// The distance from `now`, for example "2 hours ago".
    case relative
}

/// Contract for turning a `SyzygyTimestamp` into display text.
///
/// Foundation ships no implementation; the UI layer or the app supplies one.
public protocol DateFormatting: Sendable {
    /// Formats `timestamp` in `style`. `now` is used by `.relative` only.
    func format(timestamp: SyzygyTimestamp, style: SyzygyDateStyle, now: SyzygyTimestamp) -> String
}
