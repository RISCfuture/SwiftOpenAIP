public import Foundation

/// Narrows a Core API query for ``Airport`` records.
public struct AirportFilter: RecordFilter {

  /// The criteria every layer's query accepts.
  public var common: CommonFilter

  /// Only airports of these kinds. Any kind if empty.
  public var types: Set<AirportType>

  /// Only airports that accept at least one of these kinds of traffic. Any if empty.
  public var trafficTypes: Set<Airport.TrafficType>

  /// Only airports that do (`true`) or don't (`false`) require prior permission. Either if
  /// `nil`.
  public var requiresPPR: Bool?

  /// Only airports that are (`true`) or aren't (`false`) private. Either if `nil`.
  public var isPrivate: Bool?

  /// Whether to match only airports that have parachuting. If `false`, any airport matches:
  /// the API can't select airports without it.
  public var hasSkydiveActivity: Bool

  /// Whether to match only airports where gliders may launch only by winch. If `false`, any
  /// airport matches: the API can't select airports without the restriction.
  public var isWinchOnly: Bool

  /// Only airports that sell at least one of these fuels. Any if empty.
  public var fuelTypes: Set<Airport.FuelType>

  /// Only airports that offer at least one of these glider launches. Any if empty.
  public var gliderTowing: Set<Airport.GliderTowing>

  /// Only airports that offer at least one of these handling services. Any if empty.
  public var handlingFacilities: Set<Airport.HandlingFacility>

  /// Only airports that offer at least one of these passenger services. Any if empty.
  public var passengerFacilities: Set<Airport.PassengerFacility>

  /// The query's parameters, omitting criteria that are not set.
  public var queryItems: [URLQueryItem] {
    common.queryItems
      + Self.items("type", types)
      + Self.items("trafficType", trafficTypes)
      + Self.item("ppr", requiresPPR)
      + Self.item("private", isPrivate)
      + Self.flag("skydiveActivity", hasSkydiveActivity)
      + Self.flag("winchOnly", isWinchOnly)
      + Self.items("servicesFuelType", fuelTypes)
      + Self.items("servicesGliderTowing", gliderTowing)
      + Self.items("servicesHandlingFacility", handlingFacilities)
      + Self.items("servicesPassengerFacility", passengerFacilities)
  }

  /// Creates a filter that matches every record.
  public init() {
    self.init(common: CommonFilter())
  }

  /**
   Creates a filter. With no arguments, it matches every record.

   - Parameters:
     - common: The criteria every layer's query accepts.
     - types: Only airports of these kinds.
     - trafficTypes: Only airports that accept at least one of these kinds of traffic.
     - requiresPPR: Only airports that do or don't require prior permission.
     - isPrivate: Only airports that are or aren't private.
     - hasSkydiveActivity: Whether to match only airports that have parachuting.
     - isWinchOnly: Whether to match only airports where gliders may launch only by winch.
     - fuelTypes: Only airports that sell at least one of these fuels.
     - gliderTowing: Only airports that offer at least one of these glider launches.
     - handlingFacilities: Only airports that offer at least one of these handling services.
     - passengerFacilities: Only airports that offer at least one of these passenger
       services.
   */
  public init(
    common: CommonFilter = .init(),
    types: Set<AirportType> = [],
    trafficTypes: Set<Airport.TrafficType> = [],
    requiresPPR: Bool? = nil,
    isPrivate: Bool? = nil,
    hasSkydiveActivity: Bool = false,
    isWinchOnly: Bool = false,
    fuelTypes: Set<Airport.FuelType> = [],
    gliderTowing: Set<Airport.GliderTowing> = [],
    handlingFacilities: Set<Airport.HandlingFacility> = [],
    passengerFacilities: Set<Airport.PassengerFacility> = []
  ) {
    self.common = common
    self.types = types
    self.trafficTypes = trafficTypes
    self.requiresPPR = requiresPPR
    self.isPrivate = isPrivate
    self.hasSkydiveActivity = hasSkydiveActivity
    self.isWinchOnly = isWinchOnly
    self.fuelTypes = fuelTypes
    self.gliderTowing = gliderTowing
    self.handlingFacilities = handlingFacilities
    self.passengerFacilities = passengerFacilities
  }
}
