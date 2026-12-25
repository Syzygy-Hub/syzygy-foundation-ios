/// A rule that validates a value of one type and returns a `ValidationResult`.
public protocol ValidationRule<Value>: Sendable {
    /// The type of value this rule validates.
    associatedtype Value
    /// Validates the value.
    func validate(_ value: Value) -> ValidationResult
}
