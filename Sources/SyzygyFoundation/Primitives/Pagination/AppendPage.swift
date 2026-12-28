/// Joins the next page onto a paged `LoadState`, ignoring repeated page numbers.
///
/// - With no current value, or when `next` is page 1, the result holds `next`.
/// - When `next` directly follows the current page, its items are appended and its metadata is used.
/// - Any other page number (repeated, old or skipping ahead) leaves the value as it was.
///
/// - Returns: `loaded`, or `empty` when the resulting page has no items.
public func appendPage<T>(current: LoadState<Page<T>>, next: Page<T>) -> LoadState<Page<T>> {
    let page: Page<T>
    if let value = current.value, next.pageNumber != 1 {
        if next.pageNumber == value.pageNumber + 1 {
            page = Page(
                items: value.items + next.items,
                totalCount: next.totalCount,
                pageNumber: next.pageNumber,
                pageSize: next.pageSize
            )
        } else {
            page = value
        }
    } else {
        page = next
    }
    return current.succeed(page, isEmpty: page.isEmpty)
}
