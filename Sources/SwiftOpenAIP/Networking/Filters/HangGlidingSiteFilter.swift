public import Foundation

/// Narrows a Core API query for ``HangGlidingSite`` records.
public struct HangGlidingSiteFilter: RecordFilter {

  /// The criteria every layer's query accepts.
  public var common: CommonFilter

  /// Only sites of these types. Any type if empty.
  public var types: Set<HangGlidingSiteType>

  /// Only sites suitable for at least one of these kinds of aircraft. Any if empty.
  public var categories: Set<HangGlidingSite.Category>

  /// Only sites reached by at least one of these means. Any if empty.
  public var access: Set<HangGlidingSite.Access>

  /// Whether to match only certified sites. If `false`, any site matches: the API can't
  /// select sites that aren't certified.
  public var isCertified: Bool

  /// Only sites suitable for at least one of these wind directions. Any if empty.
  public var suitableWindDirections: Set<CompassPoint>

  /// The query's parameters, omitting criteria that are not set.
  public var queryItems: [URLQueryItem] {
    common.queryItems
      + Self.items("type", types)
      + Self.items("category", categories)
      + Self.items("access", access)
      + Self.flag("certified", isCertified)
      + Self.items("suitableWindDirection", suitableWindDirections)
  }

  /// Creates a filter that matches every record.
  public init() {
    self.init(common: CommonFilter())
  }

  /**
   Creates a filter. With no arguments, it matches every record.

   - Parameters:
     - common: The criteria every layer's query accepts.
     - types: Only sites of these types.
     - categories: Only sites suitable for at least one of these kinds of aircraft.
     - access: Only sites reached by at least one of these means.
     - isCertified: Whether to match only certified sites.
     - suitableWindDirections: Only sites suitable for at least one of these wind directions.
   */
  public init(
    common: CommonFilter = .init(),
    types: Set<HangGlidingSiteType> = [],
    categories: Set<HangGlidingSite.Category> = [],
    access: Set<HangGlidingSite.Access> = [],
    isCertified: Bool = false,
    suitableWindDirections: Set<CompassPoint> = []
  ) {
    self.common = common
    self.types = types
    self.categories = categories
    self.access = access
    self.isCertified = isCertified
    self.suitableWindDirections = suitableWindDirections
  }
}
