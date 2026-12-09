public import Foundation

/**
 Narrows a Core API query for the airspaces around RC airfields.

 The endpoint accepts fewer criteria than the other layers' queries, so this filter has no
 ``CommonFilter``.
 */
public struct RCAirfieldAirspaceFilter: RecordFilter {

  /// Only airspaces in this country. Any country if `nil`.
  public var country: Locale.Region?

  /// Only airspaces whose searchable fields, such as the name, match this text, ignoring case.
  /// Any if `nil`.
  public var search: String?

  /// The field to sort airspaces by, such as `name`. Airspaces are in OpenAIP's order if `nil`.
  public var sortBy: String?

  /// Whether airspaces are sorted in descending order of ``sortBy``.
  public var sortDescending: Bool

  /// The query's parameters, omitting criteria that are not set.
  public var queryItems: [URLQueryItem] {
    CommonFilter(
      country: country,
      search: search,
      sortBy: sortBy,
      sortDescending: sortDescending
    )
    .queryItems
  }

  /// Creates a filter that matches every airspace.
  public init() {
    self.init(country: nil)
  }

  /**
   Creates a filter. With no arguments, it matches every airspace.

   - Parameters:
     - country: Only airspaces in this country.
     - search: Only airspaces whose searchable fields match this text, ignoring case.
     - sortBy: The field to sort airspaces by, such as `name`.
     - sortDescending: Whether airspaces are sorted in descending order of `sortBy`.
   */
  public init(
    country: Locale.Region? = nil,
    search: String? = nil,
    sortBy: String? = nil,
    sortDescending: Bool = false
  ) {
    self.country = country
    self.search = search
    self.sortBy = sortBy
    self.sortDescending = sortDescending
  }
}
