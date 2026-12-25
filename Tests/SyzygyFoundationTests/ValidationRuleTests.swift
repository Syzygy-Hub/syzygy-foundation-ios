import Testing
import SyzygyFoundation

@Suite struct ValidationRuleTests {
    private struct NotEmpty: ValidationRule {
        func validate(_ value: String) -> ValidationResult {
            value.isEmpty ? .invalid(messages: ["Required"]) : .valid
        }
    }

    @Test func validatesItsDeclaredType() {
        let rule: any ValidationRule<String> = NotEmpty()
        #expect(rule.validate("a") == .valid)
        #expect(rule.validate("") == .invalid(messages: ["Required"]))
    }
}
