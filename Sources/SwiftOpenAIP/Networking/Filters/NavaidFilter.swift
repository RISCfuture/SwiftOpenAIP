public import Foundation

/// Narrows a Core API query for ``Navaid`` records.
public struct NavaidFilter: RecordFilter {

  /// The criteria every layer's query accepts.
  public var common: CommonFilter

  /// Only navaids of these types. Any type if empty.
  public var types: Set<NavaidType>

  /// Whether to match only navaids aligned to true north. If `false`, any navaid matches: the
  /// API can't select navaids that aren't.
  public var isAlignedTrueNorth: Bool

  /// The query's parameters, omitting criteria that are not set.
  public var queryItems: [URLQueryItem] {
    common.queryItems
      + Self.items("type", types)
      + Self.flag("alignedTrueNorth", isAlignedTrueNorth)
  }

  /// Creates a filter that matches every record.
  public init() {
    self.init(common: CommonFilter())
  }

  /**
   Creates a filter. With no arguments, it matches every record.

   - Parameters:
     - common: The criteria every layer's query accepts.
     - types: Only navaids of these types.
     - isAlignedTrueNorth: Whether to match only navaids aligned to true north.
   */
  public init(
    common: CommonFilter = .init(),
    types: Set<NavaidType> = [],
    isAlignedTrueNorth: Bool = false
  ) {
    self.common = common
    self.types = types
    self.isAlignedTrueNorth = isAlignedTrueNorth
  }
}
