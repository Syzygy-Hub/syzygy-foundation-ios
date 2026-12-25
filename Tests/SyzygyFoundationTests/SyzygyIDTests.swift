import Testing
import Foundation
import SyzygyFoundation

struct SyzygyIDTests {
    @Test func encodesAndDecodesAsPlainString() throws {
        struct Phantom {}
        let data = try JSONEncoder().encode([SyzygyID<Phantom>(rawValue: "abc")])
        #expect(String(bytes: data, encoding: .utf8) == #"["abc"]"#)
        let decoded = try JSONDecoder().decode([SyzygyID<Phantom>].self, from: data)
        #expect(decoded.first?.rawValue == "abc")
    }

    // id.generate-unique-and-non-empty
    @Test func generateProducesUniqueIDs() {
        struct Phantom {}
        let idOne = SyzygyID<Phantom>.generate()
        let idTwo = SyzygyID<Phantom>.generate()
        #expect(idOne != idTwo)
        #expect(!idOne.rawValue.isEmpty)
    }

    @Test func rawValueRoundTrip() {
        struct Phantom {}
        let identifier = SyzygyID<Phantom>(rawValue: "abc-123")
        #expect(identifier.rawValue == "abc-123")
        #expect(identifier.description == "abc-123")
    }

    @Test func comparable() {
        struct Phantom {}
        let low = SyzygyID<Phantom>(rawValue: "aaa")
        let high = SyzygyID<Phantom>(rawValue: "zzz")
        #expect(low < high)
        #expect(!(high < low))
    }
}
