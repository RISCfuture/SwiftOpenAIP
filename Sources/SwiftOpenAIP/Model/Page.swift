/// One page of the records a Core API query matched.
public struct Page<Record: OpenAIPRecord>: Sendable, Codable, Hashable {

  /// This page's number, counting from 1.
  public let page: UInt

  /// The most records a page holds.
  public let limit: UInt

  /// How many records the query matched, across every page.
  public let totalCount: UInt

  /// How many pages the query's records span.
  public let totalPages: UInt

  /// The next page's number, or `nil` if this is the last page.
  public let nextPage: UInt?

  /// The records on this page that could be read.
  public let items: [Record]

  /**
   Creates a page of records.

   - Parameters:
     - page: This page's number, counting from 1.
     - limit: The most records a page holds.
     - totalCount: How many records the query matched, across every page.
     - totalPages: How many pages the query's records span.
     - nextPage: The next page's number, or `nil` if this is the last page.
     - items: The records on this page.
   */
  public init(
    page: UInt,
    limit: UInt,
    totalCount: UInt,
    totalPages: UInt,
    nextPage: UInt?,
    items: [Record]
  ) {
    self.page = page
    self.limit = limit
    self.totalCount = totalCount
    self.totalPages = totalPages
    self.nextPage = nextPage
    self.items = items
  }
}
