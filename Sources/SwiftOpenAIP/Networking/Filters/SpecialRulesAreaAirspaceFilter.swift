public import Foundation

/**
 Narrows a Core API query for the airspaces made from special rules areas.

 The endpoint ignores every criterion but the country, so this filter has no ``CommonFilter``.
 */
public struct SpecialRulesAreaAirspaceFilter: RecordFilter {

  /// Only airspaces in this country. Any country if `nil`.
  public var country: Locale.Region?

  /// The query's parameters, omitting criteria that are not set.
  public var queryItems: [URLQueryItem] {
    CommonFilter(country: country).queryItems
  }

  /// Creates a filter that matches every airspace.
  public init() {
    self.init(country: nil)
  }

  /**
   Creates a filter. With no arguments, it matches every airspace.

   - Parameter country: Only airspaces in this country.
   */
  public init(country: Locale.Region? = nil) {
    self.country = country
  }
}
