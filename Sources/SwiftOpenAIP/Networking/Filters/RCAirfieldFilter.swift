public import Foundation

/// Narrows a Core API query for ``RCAirfield`` records.
public struct RCAirfieldFilter: RecordFilter {

  /// The criteria every layer's query accepts.
  public var common: CommonFilter

  /// Whether to match only airfields that allow combustion-powered aircraft. If `false`, any
  /// airfield matches: the API can't select airfields that don't.
  public var allowsCombustion: Bool

  /// Whether to match only airfields that allow electric-powered aircraft. If `false`, any
  /// airfield matches.
  public var allowsElectric: Bool

  /// Whether to match only airfields that allow turbine-powered aircraft. If `false`, any
  /// airfield matches.
  public var allowsTurbine: Bool

  /// The query's parameters, omitting criteria that are not set.
  public var queryItems: [URLQueryItem] {
    common.queryItems
      + Self.flag("combustion", allowsCombustion)
      + Self.flag("electric", allowsElectric)
      + Self.flag("turbine", allowsTurbine)
  }

  /// Creates a filter that matches every record.
  public init() {
    self.init(common: CommonFilter())
  }

  /**
   Creates a filter. With no arguments, it matches every record.

   - Parameters:
     - common: The criteria every layer's query accepts.
     - allowsCombustion: Whether to match only airfields that allow combustion-powered
       aircraft.
     - allowsElectric: Whether to match only airfields that allow electric-powered aircraft.
     - allowsTurbine: Whether to match only airfields that allow turbine-powered aircraft.
   */
  public init(
    common: CommonFilter = .init(),
    allowsCombustion: Bool = false,
    allowsElectric: Bool = false,
    allowsTurbine: Bool = false
  ) {
    self.common = common
    self.allowsCombustion = allowsCombustion
    self.allowsElectric = allowsElectric
    self.allowsTurbine = allowsTurbine
  }
}
