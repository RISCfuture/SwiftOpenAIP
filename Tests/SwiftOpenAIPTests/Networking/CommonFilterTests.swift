import Foundation
import SwiftOpenAIP
import Testing

@Suite
struct `Common query criteria` {
  @Test
  func `renders only the criteria that are set`() {
    #expect(CommonFilter().queryItems.isEmpty)
    #expect(
      CommonFilter(country: Locale.Region("CH"), search: "Zur").queryItems == [
        URLQueryItem(name: "country", value: "CH"),
        URLQueryItem(name: "search", value: "Zur")
      ]
    )
  }

  @Test
  func `renders every criterion, with the date in ISO 8601`() {
    let filter = CommonFilter(
      country: Locale.Region("DE"),
      updatedAfter: Date(timeIntervalSince1970: 1_761_287_955.5),
      search: "Rhein",
      searchAnywhere: true,
      sortBy: "name",
      sortDescending: true
    )
    #expect(
      filter.queryItems == [
        URLQueryItem(name: "country", value: "DE"),
        URLQueryItem(name: "updatedAfter", value: "2025-10-24T06:39:15.500Z"),
        URLQueryItem(name: "search", value: "Rhein"),
        URLQueryItem(name: "searchOptLwc", value: "true"),
        URLQueryItem(name: "sortBy", value: "name"),
        URLQueryItem(name: "sortDesc", value: "true")
      ]
    )
  }

  @Test
  func `omits the sort direction without a sort field`() {
    #expect(CommonFilter(sortDescending: true).queryItems.isEmpty)
  }
}
