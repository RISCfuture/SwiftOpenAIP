public import Foundation

/// Narrows a Core API query for ``ReportingPoint`` records.
public struct ReportingPointFilter: RecordFilter {

  /// The criteria every layer's query accepts.
  public var common: CommonFilter

  /// Only reporting points that serve the airport with this OpenAIP identifier. Any if `nil`.
  public var airportID: String?

  /// The query's parameters, omitting criteria that are not set.
  public var queryItems: [URLQueryItem] {
    common.queryItems + (airportID.map { [URLQueryItem(name: "airport", value: $0)] } ?? [])
  }

  /// Creates a filter that matches every record.
  public init() {
    self.init(common: CommonFilter())
  }

  /**
   Creates a filter. With no arguments, it matches every record.

   - Parameters:
     - common: The criteria every layer's query accepts.
     - airportID: Only reporting points that serve the airport with this OpenAIP identifier.
   */
  public init(common: CommonFilter = .init(), airportID: String? = nil) {
    self.common = common
    self.airportID = airportID
  }
}
