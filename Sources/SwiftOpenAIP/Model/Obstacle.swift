public import Foundation

/// A man-made obstacle to flight, such as a tower or wind turbine.
public struct Obstacle: OpenAIPRecord {

  /// The filter that narrows a Core API query for records of this type.
  public typealias Filter = ObstacleFilter

  /// ``Layer/obstacles``.
  public static let layer = Layer.obstacles

  /// Reads obstacles from JSON.
  public static let parser = RecordParser<Self>()

  /// OpenAIP's identifier for the record.
  public let id: String

  /// The name.
  public let name: String

  /// The kind of obstacle, or `nil` if the record doesn't say.
  public let type: ObstacleType?

  /// The countries the obstacle is in.
  public let countries: [Locale.Region]

  /// The obstacle's position, with the elevation of its base above mean sea level.
  public let location: Location

  /// The height of the obstacle's base above the WGS-84 ellipsoid.
  public let ellipsoidHeight: Measurement<UnitLength>?

  /// The height of the geoid above the WGS-84 ellipsoid at the obstacle's position.
  public let geoidHeight: Measurement<UnitLength>?

  /// The obstacle's height above ground level, or `nil` if OpenAIP doesn't know it.
  public let height: Measurement<UnitLength>?

  /// The identifier of the OpenStreetMap element the obstacle was imported from.
  public let OSMID: UInt64?

  /**
   The tags of the OpenStreetMap element the obstacle was imported from.

   A tag whose value is an object of strings is kept as that object's compact
   JSON text.
   */
  public let OSMTags: [String: String]

  /// When the OpenStreetMap element was last updated.
  public let OSMUpdatedAt: Date?

  /// When OpenAIP created the record.
  public let createdAt: Date?

  /// When OpenAIP last updated the record.
  public let updatedAt: Date?

  /**
   Creates a record.

   - Parameters:
     - id: OpenAIP's identifier for the record.
     - name: The name.
     - type: The kind of obstacle.
     - countries: The countries the obstacle is in.
     - location: The obstacle's position, with the elevation of its base.
     - ellipsoidHeight: The height of the obstacle's base above the WGS-84 ellipsoid.
     - geoidHeight: The height of the geoid above the WGS-84 ellipsoid.
     - height: The obstacle's height above ground level.
     - OSMID: The identifier of the OpenStreetMap element the obstacle was imported from.
     - OSMTags: The tags of that OpenStreetMap element.
     - OSMUpdatedAt: When that OpenStreetMap element was last updated.
     - createdAt: When OpenAIP created the record.
     - updatedAt: When OpenAIP last updated the record.
   */
  public init(
    id: String,
    name: String,
    type: ObstacleType? = nil,
    countries: [Locale.Region] = [],
    location: Location,
    ellipsoidHeight: Measurement<UnitLength>? = nil,
    geoidHeight: Measurement<UnitLength>? = nil,
    height: Measurement<UnitLength>? = nil,
    OSMID: UInt64? = nil,
    OSMTags: [String: String] = [:],
    OSMUpdatedAt: Date? = nil,
    createdAt: Date? = nil,
    updatedAt: Date? = nil
  ) {
    self.id = id
    self.name = name
    self.type = type
    self.countries = countries
    self.location = location
    self.ellipsoidHeight = ellipsoidHeight
    self.geoidHeight = geoidHeight
    self.height = height
    self.OSMID = OSMID
    self.OSMTags = OSMTags
    self.OSMUpdatedAt = OSMUpdatedAt
    self.createdAt = createdAt
    self.updatedAt = updatedAt
  }
}
