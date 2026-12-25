import Testing
import Foundation
import SyzygyFoundation

struct SyzygyVersionTests {
    @Test func descriptionWithoutPrerelease() {
        let version = SyzygyVersion(1, 0, 0)
        #expect(version.description == "1.0.0")
    }

    @Test func descriptionWithPrerelease() {
        let version = SyzygyVersion(1, 2, 3, prerelease: "beta")
        #expect(version.description == "1.2.3-beta")
    }

    // version.matches-manifest
    @Test func currentVersionMatchesManifest() throws {
        let manifest = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .appendingPathComponent("../../syzygy.yml")
            .standardized
        let lines = try String(contentsOf: manifest, encoding: .utf8).split(whereSeparator: \.isNewline)
        let version = lines.first { $0.hasPrefix("version:") }?
            .dropFirst("version:".count)
            .trimmingCharacters(in: .whitespaces)
        #expect(version == SyzygyVersion.current.description)
    }

    @Test func comparable() {
        let v100 = SyzygyVersion(1, 0, 0)
        let v110 = SyzygyVersion(1, 1, 0)
        let v200 = SyzygyVersion(2, 0, 0)
        #expect(v100 < v110)
        #expect(v110 < v200)
        #expect(!(v200 < v100))
    }
}
