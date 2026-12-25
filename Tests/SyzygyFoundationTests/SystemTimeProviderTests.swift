import Testing
import SyzygyFoundation

@Suite struct SystemTimeProviderTests {
    @Test func nowTracksTheWallClock() {
        let before = SyzygyTimestamp.now()
        let now = SystemTimeProvider().now()
        #expect(before <= now)
        #expect(now <= SyzygyTimestamp.now())
    }

    @Test func sinceMeasuresElapsedTime() {
        let provider = SystemTimeProvider()
        let past = SyzygyTimestamp(millisecondsSinceEpoch: provider.now().millisecondsSinceEpoch - 5_000)
        #expect(provider.since(past) >= .seconds(5))
    }
}
