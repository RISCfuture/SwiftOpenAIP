public import Foundation

/// Narrows a Core API query for ``SpecialRulesArea`` records.
public struct SpecialRulesAreaFilter: RecordFilter {

  /// The criteria every layer's query accepts.
  public var common: CommonFilter

  /// Only areas of these types. Any type if empty.
  public var types: Set<SpecialRulesAreaType>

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
     - types: Only areas of these types.
   */
  public init(common: CommonFilter = .init(), types: Set<SpecialRulesAreaType> = []) {
    self.common = common
    self.types = types
  }
}
