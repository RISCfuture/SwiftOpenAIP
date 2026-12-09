public import Foundation

/// Narrows a Core API query for ``Obstacle`` records.
public struct ObstacleFilter: RecordFilter {

  /// The criteria every layer's query accepts.
  public var common: CommonFilter

  /// Only obstacles of these kinds. Any kind if empty.
  public var types: Set<ObstacleType>

  /// The query's parameters, omitting criteria that are not set.
  public var queryItems: [URLQueryItem] {
    common.queryItems + Self.items("type", types)
  }

  /// Creates a filter that matches every record.
  public init() {
    self.init(common: CommonFilter())
  }

  /**
   Creates a filter. With no arguments, it matches every record.

   - Parameters:
     - common: The criteria every layer's query accepts.
     - types: Only obstacles of these kinds.
   */
  public init(common: CommonFilter = .init(), types: Set<ObstacleType> = []) {
    self.common = common
    self.types = types
  }
}
