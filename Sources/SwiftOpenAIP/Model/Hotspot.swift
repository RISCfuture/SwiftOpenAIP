public import Foundation

/// A place where thermals reliably form, for gliders, hang gliders, and paragliders.
public struct Hotspot: OpenAIPRecord {

  /// The filter that narrows a Core API query for records of this type.
  public typealias Filter = HotspotFilter

  /// ``Layer/hotspots``.
  public static let layer = Layer.hotspots

  /// Reads hotspots from JSON.
  public static let parser = RecordParser<Self>()

  /// OpenAIP's identifier for the record.
  public let id: String

  /// The name.
  public let name: String

  /// Whether the lift comes from natural or man-made sources, if known.
  public let type: HotspotType?

  /// How dependably the hotspot produces lift, if known.
  public let reliability: Reliability?

  /// How regularly the hotspot produces lift, if known.
  public let occurrence: Occurrence?

  /// The kinds of aircraft the hotspot suits. Empty if it is not restricted to any.
  public let categories: Set<Category>

  /// The countries the hotspot is in.
  public let countries: [Locale.Region]

  /// The hotspot's position, with its elevation.
  public let location: Location

  /// The height of the geoid above the WGS-84 ellipsoid at the hotspot.
  public let geoidHeight: Measurement<UnitLength>?

  /// The parts of the day when the hotspot may work.
  public let timesOfDay: Set<PartOfDay>

  /// The parts of the day when the hotspot works best.
  public let favorableTimesOfDay: Set<PartOfDay>

  /// The wind directions in which the hotspot works best.
  public let favorableWindDirections: Set<CompassPoint>

  /// The wind directions the hotspot requires in order to work.
  public let requiredWindDirections: Set<CompassPoint>

  /// Free-form notes.
  public let remarks: String?

  /// When the record was created.
  public let createdAt: Date?

  /// When the record was last changed.
  public let updatedAt: Date?

  /**
   Creates a record.

   - Parameters:
     - id: OpenAIP's identifier for the record.
     - name: The name.
     - type: Whether the lift comes from natural or man-made sources.
     - reliability: How dependably the hotspot produces lift.
     - occurrence: How regularly the hotspot produces lift.
     - categories: The kinds of aircraft the hotspot suits.
     - countries: The countries the hotspot is in.
     - location: The hotspot's position, with its elevation.
     - geoidHeight: The height of the geoid above the WGS-84 ellipsoid at the hotspot.
     - timesOfDay: The parts of the day when the hotspot may work.
     - favorableTimesOfDay: The parts of the day when the hotspot works best.
     - favorableWindDirections: The wind directions in which the hotspot works best.
     - requiredWindDirections: The wind directions the hotspot requires in order to work.
     - remarks: Free-form notes.
     - createdAt: When the record was created.
     - updatedAt: When the record was last changed.
   */
  public init(
    id: String,
    name: String,
    type: HotspotType? = nil,
    reliability: Reliability? = nil,
    occurrence: Occurrence? = nil,
    categories: Set<Category> = [],
    countries: [Locale.Region] = [],
    location: Location,
    geoidHeight: Measurement<UnitLength>? = nil,
    timesOfDay: Set<PartOfDay> = [],
    favorableTimesOfDay: Set<PartOfDay> = [],
    favorableWindDirections: Set<CompassPoint> = [],
    requiredWindDirections: Set<CompassPoint> = [],
    remarks: String? = nil,
    createdAt: Date? = nil,
    updatedAt: Date? = nil
  ) {
    self.id = id
    self.name = name
    self.type = type
    self.reliability = reliability
    self.occurrence = occurrence
    self.categories = categories
    self.countries = countries
    self.location = location
    self.geoidHeight = geoidHeight
    self.timesOfDay = timesOfDay
    self.favorableTimesOfDay = favorableTimesOfDay
    self.favorableWindDirections = favorableWindDirections
    self.requiredWindDirections = requiredWindDirections
    self.remarks = remarks
    self.createdAt = createdAt
    self.updatedAt = updatedAt
  }
}
