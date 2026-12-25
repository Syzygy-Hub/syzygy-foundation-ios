/// A value in analytics event properties or user traits. There is no null case:
/// omit the key instead.
///
/// Literals convert automatically:
/// `["plan": "pro", "seats": 3, "tags": ["a"], "active": true]`.
public enum AnalyticsValue: Equatable, Hashable, Sendable {
    case string(String)
    case integer(Int)
    case decimal(Double)
    case boolean(Bool)
    case list([AnalyticsValue])
    case object([String: AnalyticsValue])
}

extension AnalyticsValue: ExpressibleByStringLiteral {
    public init(stringLiteral value: String) { self = .string(value) }
}

extension AnalyticsValue: ExpressibleByStringInterpolation {}

extension AnalyticsValue: ExpressibleByIntegerLiteral {
    public init(integerLiteral value: Int) { self = .integer(value) }
}

extension AnalyticsValue: ExpressibleByFloatLiteral {
    public init(floatLiteral value: Double) { self = .decimal(value) }
}

extension AnalyticsValue: ExpressibleByBooleanLiteral {
    public init(booleanLiteral value: Bool) { self = .boolean(value) }
}

extension AnalyticsValue: ExpressibleByArrayLiteral {
    public init(arrayLiteral elements: AnalyticsValue...) { self = .list(elements) }
}

extension AnalyticsValue: ExpressibleByDictionaryLiteral {
    /// When a literal repeats a key, the last value wins.
    public init(dictionaryLiteral elements: (String, AnalyticsValue)...) {
        self = .object(Dictionary(elements, uniquingKeysWith: { _, last in last }))
    }
}
