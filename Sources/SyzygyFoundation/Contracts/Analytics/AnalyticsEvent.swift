/// A named analytics event with typed properties and a timestamp.
///
/// Equality is deep: name, timestamp and every nested property value must match.
public struct AnalyticsEvent: Equatable, Sendable {
    public let name: String
    public let properties: [String: AnalyticsValue]
    public let timestamp: SyzygyTimestamp

    public init(name: String, properties: [String: AnalyticsValue] = [:], timestamp: SyzygyTimestamp) {
        self.name = name
        self.properties = properties
        self.timestamp = timestamp
    }

    /// Convenience initialiser — timestamp defaults to now.
    public init(name: String, properties: [String: AnalyticsValue] = [:]) {
        self.init(name: name, properties: properties, timestamp: .now())
    }
}
