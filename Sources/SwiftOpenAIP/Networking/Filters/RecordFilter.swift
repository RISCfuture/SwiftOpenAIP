public import Foundation

/// Criteria that narrow a Core API query for one layer's records.
public protocol RecordFilter: Sendable, Hashable {

  /// The query's parameters, omitting criteria that are not set.
  var queryItems: [URLQueryItem] { get }

  /// Creates a filter that matches every record.
  init()
}

extension RecordFilter {

  /// One item per code, all with the same name, in code order.
  static func items<Code: RawRepresentable<Int>>(
    _ name: String,
    _ codes: Set<Code>
  ) -> [URLQueryItem] {
    codes.map(\.rawValue).sorted().map { URLQueryItem(name: name, value: String($0)) }
  }

  /// An item holding `true` or `false`, or none if the flag is not set.
  static func item(_ name: String, _ value: Bool?) -> [URLQueryItem] {
    value.map { [URLQueryItem(name: name, value: String($0))] } ?? []
  }

  /// An item holding `true` if `isSet`, or none. For criteria the API ignores when `false`.
  static func flag(_ name: String, _ isSet: Bool) -> [URLQueryItem] {
    isSet ? [URLQueryItem(name: name, value: String(true))] : []
  }
}

/// The criteria every layer's Core API query accepts.
public struct CommonFilter: Sendable, Hashable {
  private static let dateFormat = Date.ISO8601FormatStyle(includingFractionalSeconds: true)

  /// Only records in this country. Any country if `nil`.
  public var country: Locale.Region?

  /// Only records changed after this time. Any time if `nil`.
  public var updatedAfter: Date?

  /// Only records whose searchable fields, such as the name, match this text, ignoring case.
  /// Any if `nil`.
  public var search: String?

  /// Whether ``search`` matches text anywhere in a field, rather than only at its start.
  public var searchAnywhere: Bool

  /// The field to sort records by, such as `name`. Records are in OpenAIP's order if `nil`.
  public var sortBy: String?

  /// Whether records are sorted in descending order of ``sortBy``.
  public var sortDescending: Bool

  /// The query's parameters, omitting criteria that are not set.
  public var queryItems: [URLQueryItem] {
    var items = [URLQueryItem]()
    if let country { items.append(.init(name: "country", value: country.identifier)) }
    if let updatedAfter {
      items.append(.init(name: "updatedAfter", value: updatedAfter.formatted(Self.dateFormat)))
    }
    if let search { items.append(.init(name: "search", value: search)) }
    if searchAnywhere { items.append(.init(name: "searchOptLwc", value: "true")) }
    if let sortBy {
      items.append(.init(name: "sortBy", value: sortBy))
      if sortDescending { items.append(.init(name: "sortDesc", value: "true")) }
    }
    return items
  }

  /**
   Creates criteria. With no arguments, they match every record.

   - Parameters:
     - country: Only records in this country.
     - updatedAfter: Only records changed after this time.
     - search: Only records whose searchable fields match this text, ignoring case.
     - searchAnywhere: Whether `search` matches text anywhere in a field, rather than only
       at its start.
     - sortBy: The field to sort records by, such as `name`.
     - sortDescending: Whether records are sorted in descending order of `sortBy`.
   */
  public init(
    country: Locale.Region? = nil,
    updatedAfter: Date? = nil,
    search: String? = nil,
    searchAnywhere: Bool = false,
    sortBy: String? = nil,
    sortDescending: Bool = false
  ) {
    self.country = country
    self.updatedAfter = updatedAfter
    self.search = search
    self.searchAnywhere = searchAnywhere
    self.sortBy = sortBy
    self.sortDescending = sortDescending
  }
}
