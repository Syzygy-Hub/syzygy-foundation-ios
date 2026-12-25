import Testing
import SyzygyFoundation

@Suite struct AnalyticsValueTests {
    private let time = SyzygyTimestamp(millisecondsSinceEpoch: 1)

    private func event(_ properties: [String: AnalyticsValue]) -> AnalyticsEvent {
        AnalyticsEvent(name: "e", properties: properties, timestamp: time)
    }

    @Test func literalsBuildEveryCase() {
        let value: AnalyticsValue = ["s": "a", "i": 1, "d": 1.5, "b": true, "l": [1], "o": ["k": "v"]]
        #expect(value == .object([
            "s": .string("a"), "i": .integer(1), "d": .decimal(1.5), "b": .boolean(true),
            "l": .list([.integer(1)]), "o": .object(["k": .string("v")])
        ]))
    }

    // analytics.equal-when-properties-deep-equal
    @Test func equalWhenPropertiesDeepEqual() {
        #expect(event(["a": ["b": [1, 2]]]) == event(["a": ["b": [1, 2]]]))
    }

    // analytics.unequal-when-nested-value-differs
    @Test func unequalWhenNestedValueDiffers() {
        #expect(event(["a": ["b": [1, 2]]]) != event(["a": ["b": [1, 3]]]))
    }
}
