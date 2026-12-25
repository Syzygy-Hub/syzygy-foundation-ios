/// Contract for analytics tracking.
public protocol AnalyticsProvider: Sendable {
    func track(_ event: AnalyticsEvent)
    func identify(userId: String, traits: [String: AnalyticsValue])
    func reset()
}
