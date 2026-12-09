public import Foundation

/// Narrows a Core API query for ``Hotspot`` records.
public struct HotspotFilter: RecordFilter {

  /// The criteria every layer's query accepts.
  public var common: CommonFilter

  /// Only hotspots of these types. Any type if empty.
  public var types: Set<HotspotType>

  /// Only hotspots with one of these reliabilities. Any if empty.
  public var reliabilities: Set<Hotspot.Reliability>

  /// Only hotspots with one of these occurrences. Any if empty.
  public var occurrences: Set<Hotspot.Occurrence>

  /// Only hotspots that suit at least one of these kinds of aircraft. Any if empty.
  public var categories: Set<Hotspot.Category>

  /// Only hotspots that may work at one of these parts of the day. Any if empty.
  public var timesOfDay: Set<Hotspot.PartOfDay>

  /// Only hotspots that work best at one of these parts of the day. Any if empty.
  public var favorableTimesOfDay: Set<Hotspot.PartOfDay>

  /// Only hotspots that work best in one of these wind directions. Any if empty.
  public var favorableWindDirections: Set<CompassPoint>

  /// Only hotspots that require one of these wind directions. Any if empty.
  public var requiredWindDirections: Set<CompassPoint>

  /// The query's parameters, omitting criteria that are not set.
  public var queryItems: [URLQueryItem] {
    common.queryItems
      + Self.items("type", types)
      + Self.items("reliability", reliabilities)
      + Self.items("occurrence", occurrences)
      + Self.items("category", categories)
      + Self.items("timeOfDay", timesOfDay)
      + Self.items("favTimeOfDay", favorableTimesOfDay)
      + Self.items("favWindDirection", favorableWindDirections)
      + Self.items("reqWindDirection", requiredWindDirections)
  }

  /// Creates a filter that matches every record.
  public init() {
    self.init(common: CommonFilter())
  }

  /**
   Creates a filter. With no arguments, it matches every record.

   - Parameters:
     - common: The criteria every layer's query accepts.
     - types: Only hotspots of these types.
     - reliabilities: Only hotspots with one of these reliabilities.
     - occurrences: Only hotspots with one of these occurrences.
     - categories: Only hotspots that suit at least one of these kinds of aircraft.
     - timesOfDay: Only hotspots that may work at one of these parts of the day.
     - favorableTimesOfDay: Only hotspots that work best at one of these parts of the day.
     - favorableWindDirections: Only hotspots that work best in one of these wind directions.
     - requiredWindDirections: Only hotspots that require one of these wind directions.
   */
  public init(
    common: CommonFilter = .init(),
    types: Set<HotspotType> = [],
    reliabilities: Set<Hotspot.Reliability> = [],
    occurrences: Set<Hotspot.Occurrence> = [],
    categories: Set<Hotspot.Category> = [],
    timesOfDay: Set<Hotspot.PartOfDay> = [],
    favorableTimesOfDay: Set<Hotspot.PartOfDay> = [],
    favorableWindDirections: Set<CompassPoint> = [],
    requiredWindDirections: Set<CompassPoint> = []
  ) {
    self.common = common
    self.types = types
    self.reliabilities = reliabilities
    self.occurrences = occurrences
    self.categories = categories
    self.timesOfDay = timesOfDay
    self.favorableTimesOfDay = favorableTimesOfDay
    self.favorableWindDirections = favorableWindDirections
    self.requiredWindDirections = requiredWindDirections
  }
}
