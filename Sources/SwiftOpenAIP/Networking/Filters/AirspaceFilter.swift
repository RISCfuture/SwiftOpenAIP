public import Foundation

/// Narrows a Core API query for ``Airspace`` records.
public struct AirspaceFilter: RecordFilter {

  /// The criteria every layer's query accepts.
  public var common: CommonFilter

  /// Only airspaces of these types. Any type if empty.
  public var types: Set<AirspaceType>

  /// Only airspaces of these ICAO classes. Any class if empty.
  public var ICAOClasses: Set<ICAOClass>

  /// Only airspaces designated for these activities. Any activity if empty.
  public var activities: Set<Airspace.Activity>

  /// Whether to match only airspaces activated on demand. If `false`, any airspace matches:
  /// the API can't select airspaces that aren't.
  public var activatedOnDemand: Bool

  /// Whether to match only airspaces activated on request. If `false`, any airspace matches.
  public var activatedOnRequest: Bool

  /// Whether to match only airspaces activated by NOTAM. If `false`, any airspace matches.
  public var activatedByNOTAM: Bool

  /// Whether to match only airspaces that require a special agreement. If `false`, any
  /// airspace matches.
  public var requiresSpecialAgreement: Bool

  /// Whether to match only unofficial airspaces with compliance requested. If `false`, any
  /// airspace matches.
  public var complianceRequested: Bool

  /// The query's parameters, omitting criteria that are not set.
  public var queryItems: [URLQueryItem] {
    common.queryItems
      + Self.items("type", types)
      + Self.items("icaoClass", ICAOClasses)
      + Self.items("activity", activities)
      + Self.flag("onDemand", activatedOnDemand)
      + Self.flag("onRequest", activatedOnRequest)
      + Self.flag("byNotam", activatedByNOTAM)
      + Self.flag("specialAgreement", requiresSpecialAgreement)
      + Self.flag("requestCompliance", complianceRequested)
  }

  /// Creates a filter that matches every record.
  public init() {
    self.init(common: CommonFilter())
  }

  /**
   Creates a filter. With no arguments, it matches every record.

   - Parameters:
     - common: The criteria every layer's query accepts.
     - types: Only airspaces of these types.
     - ICAOClasses: Only airspaces of these ICAO classes.
     - activities: Only airspaces designated for these activities.
     - activatedOnDemand: Whether to match only airspaces activated on demand.
     - activatedOnRequest: Whether to match only airspaces activated on request.
     - activatedByNOTAM: Whether to match only airspaces activated by NOTAM.
     - requiresSpecialAgreement: Whether to match only airspaces that require a special
       agreement.
     - complianceRequested: Whether to match only unofficial airspaces with compliance
       requested.
   */
  public init(
    common: CommonFilter = .init(),
    types: Set<AirspaceType> = [],
    ICAOClasses: Set<ICAOClass> = [],
    activities: Set<Airspace.Activity> = [],
    activatedOnDemand: Bool = false,
    activatedOnRequest: Bool = false,
    activatedByNOTAM: Bool = false,
    requiresSpecialAgreement: Bool = false,
    complianceRequested: Bool = false
  ) {
    self.common = common
    self.types = types
    self.ICAOClasses = ICAOClasses
    self.activities = activities
    self.activatedOnDemand = activatedOnDemand
    self.activatedOnRequest = activatedOnRequest
    self.activatedByNOTAM = activatedByNOTAM
    self.requiresSpecialAgreement = requiresSpecialAgreement
    self.complianceRequested = complianceRequested
  }
}
