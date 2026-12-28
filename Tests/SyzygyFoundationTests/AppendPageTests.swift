import Testing
import SyzygyFoundation

struct AppendPageTests {
    private func page(_ items: [Int], number: Int, total: Int = 6, size: Int = 2) -> Page<Int> {
        Page(items: items, totalCount: total, pageNumber: number, pageSize: size)
    }

    private func loaded(_ state: LoadState<Page<Int>>) -> Page<Int>? {
        if case .loaded(let value) = state { return value }
        return nil
    }

    @Test func noCurrentValueHoldsNext() {
        let next = page([5, 6], number: 3)
        #expect(loaded(appendPage(current: LoadState(), next: next)) == next)
        #expect(loaded(appendPage(current: .empty, next: next)) == next)
        let failed = LoadState<Page<Int>>.failed(error: SyzygyFoundationError.timeout, previous: nil)
        #expect(loaded(appendPage(current: failed, next: next)) == next)
    }

    @Test func pageOneReplaces() {
        let current = LoadState.loaded(value: page([1, 2, 3, 4], number: 2))
        let next = page([9], number: 1, total: 1)
        #expect(loaded(appendPage(current: current, next: next)) == next)
    }

    @Test func followingPageIsAppendedWithNewMetadata() {
        let current = LoadState.loaded(value: page([1, 2], number: 1))
        let next = page([3, 4], number: 2, total: 7, size: 3)
        let result = loaded(appendPage(current: current, next: next))
        #expect(result == page([1, 2, 3, 4], number: 2, total: 7, size: 3))
    }

    @Test func otherPageNumbersLeaveTheValue() {
        let value = page([1, 2, 3, 4], number: 2)
        let current = LoadState.loaded(value: value)
        for number in [2, 0, 4] {
            #expect(loaded(appendPage(current: current, next: page([8], number: number))) == value)
        }
    }

    @Test func refreshingAndFailedStatesBecomeLoaded() {
        let value = page([1, 2], number: 1)
        let next = page([3, 4], number: 2)
        let states: [LoadState<Page<Int>>] = [
            .loading(previous: value),
            .failed(error: SyzygyFoundationError.timeout, previous: value)
        ]
        for state in states {
            #expect(loaded(appendPage(current: state, next: next))?.items == [1, 2, 3, 4])
            #expect(loaded(appendPage(current: state, next: value)) == value)
        }
    }

    @Test func emptyResultingPageIsEmpty() {
        let result = appendPage(current: LoadState(), next: page([], number: 1, total: 0))
        guard case .empty = result else {
            Issue.record("expected empty")
            return
        }
    }
}
