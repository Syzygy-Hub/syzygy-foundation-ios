import Testing
import SyzygyFoundation

struct LoadStateTests {
    private let failure = SyzygyFoundationError.timeout

    @Test func startsLoadingWithNoPrevious() {
        let state = LoadState<Int>()
        guard case .loading(let previous) = state else {
            Issue.record("expected loading")
            return
        }
        #expect(previous == nil)
        #expect(state.isLoading)
        #expect(state.value == nil)
        #expect(state.error == nil)
    }

    @Test func valueIsLoadedValueElsePrevious() {
        #expect(LoadState.loaded(value: 1).value == 1)
        #expect(LoadState.loading(previous: 2).value == 2)
        #expect(LoadState.failed(error: failure, previous: 3).value == 3)
        #expect(LoadState<Int>.empty.value == nil)
        #expect(LoadState<Int>.failed(error: failure, previous: nil).value == nil)
    }

    @Test func errorOnlyWhenFailed() {
        #expect(LoadState<Int>.failed(error: failure, previous: nil).error?.code == .timeout)
        #expect(LoadState.loaded(value: 1).error == nil)
        #expect(LoadState.loading(previous: 1).error == nil)
        #expect(LoadState<Int>.empty.error == nil)
    }

    @Test func isLoadingOnlyWhenLoading() {
        #expect(LoadState.loading(previous: 1).isLoading)
        #expect(!LoadState.loaded(value: 1).isLoading)
        #expect(!LoadState<Int>.empty.isLoading)
        #expect(!LoadState<Int>.failed(error: failure, previous: nil).isLoading)
    }

    @Test func startLoadingKeepsValue() {
        let states: [LoadState<Int>] = [
            .loaded(value: 5), .loading(previous: 5), .failed(error: failure, previous: 5)
        ]
        for state in states {
            let next = state.startLoading()
            #expect(next.isLoading)
            #expect(next.value == 5)
        }
        #expect(LoadState<Int>.empty.startLoading().value == nil)
    }

    @Test func succeedReturnsLoadedByDefault() {
        guard case .loaded(let value) = LoadState<Int>().succeed(7) else {
            Issue.record("expected loaded")
            return
        }
        #expect(value == 7)
    }

    @Test func succeedReturnsEmptyWhenAskedTo() {
        let state = LoadState.loaded(value: [1]).succeed([], isEmpty: true)
        guard case .empty = state else {
            Issue.record("expected empty")
            return
        }
        #expect(state.value == nil)
    }

    @Test func failKeepsValue() {
        let state = LoadState.loaded(value: 5).startLoading().fail(failure)
        guard case .failed = state else {
            Issue.record("expected failed")
            return
        }
        #expect(state.value == 5)
        #expect(state.error?.code == .timeout)
        #expect(LoadState<Int>().fail(failure).value == nil)
    }

    @Test func mapKeepsStateAndError() {
        let loading = LoadState.loading(previous: 2).map { "\($0)" }
        #expect(loading.isLoading)
        #expect(loading.value == "2")

        guard case .loaded(let value) = LoadState.loaded(value: 3).map({ $0 * 2 }) else {
            Issue.record("expected loaded")
            return
        }
        #expect(value == 6)

        let failed = LoadState.failed(error: failure, previous: 4).map { $0 + 1 }
        #expect(failed.value == 5)
        #expect(failed.error?.code == .timeout)

        guard case .empty = LoadState<Int>.empty.map({ $0 }) else {
            Issue.record("expected empty")
            return
        }
        #expect(LoadState<Int>().map { $0 }.value == nil)
    }

    @Test func statesCompareByContent() {
        #expect(LoadState.loaded(value: 1) == .loaded(value: 1))
        #expect(LoadState.loaded(value: 1) != .loaded(value: 2))
        #expect(LoadState<Int>() == .loading(previous: nil))
        #expect(LoadState<Int>.empty != LoadState<Int>())
        let states = LoadState<Int>.loaded(value: 3)
        #expect(states.startLoading() == .loading(previous: 3))
    }
}
