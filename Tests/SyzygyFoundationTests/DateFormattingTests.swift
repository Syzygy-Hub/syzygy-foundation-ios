import Testing
import SyzygyFoundation

/// Proves the contract can be implemented outside Foundation.
private struct EchoDateFormatter: DateFormatting {
    func format(timestamp: SyzygyTimestamp, style: SyzygyDateStyle, now: SyzygyTimestamp) -> String {
        "\(style) \(timestamp.millisecondsSinceEpoch) \(now.millisecondsSinceEpoch)"
    }
}

struct DateFormattingTests {
    @Test func stylesAreShortMediumTimeRelative() {
        #expect(SyzygyDateStyle.allCases == [.short, .medium, .time, .relative])
    }

    @Test func contractPassesTimestampStyleAndNow() {
        let formatter: any DateFormatting = EchoDateFormatter()
        let text = formatter.format(
            timestamp: SyzygyTimestamp(millisecondsSinceEpoch: 1),
            style: .relative,
            now: SyzygyTimestamp(millisecondsSinceEpoch: 2)
        )
        #expect(text == "relative 1 2")
    }
}
