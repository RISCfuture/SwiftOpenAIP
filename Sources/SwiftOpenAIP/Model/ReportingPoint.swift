public import Foundation

/// A visual reporting point used by VFR traffic arriving at or departing from airports.
public struct ReportingPoint: OpenAIPRecord {

  /// The filter that narrows a Core API query for records of this type.
  public typealias Filter = ReportingPointFilter

  /// ``Layer/reportingPoints``.
  public static let layer = Layer.reportingPoints

  /// Reads reporting points from JSON.
  public static let parser = RecordParser<Self>()

  /// OpenAIP's identifier for the record.
  public let id: String

  /// The name.
  public let name: String

  /// Whether traffic must report at this point, or `nil` if OpenAIP doesn't say.
  public let isCompulsory: Bool?

  /// The countries the reporting point belongs to.
  public let countries: [Locale.Region]

  /// The reporting point's position, with its elevation above mean sea level when known.
  public let location: Location

  /// The height of the geoid above the WGS-84 ellipsoid at the reporting point.
  public let geoidHeight: Measurement<UnitLength>?

  /// The OpenAIP identifiers of the airports the reporting point serves. Resolve them with
  /// ``OpenAIPDataset/airports(for:)``.
  public let airportIDs: [String]

  /// Free-form remarks, such as the point's VFR chart designator.
  public let remarks: String?

  /// When the record was created in OpenAIP.
  public let createdAt: Date?

  /// When the record was last changed in OpenAIP.
  public let updatedAt: Date?

  /**
   Creates a record.

   - Parameters:
     - id: OpenAIP's identifier for the record.
     - name: The name.
     - isCompulsory: Whether traffic must report at this point.
     - countries: The countries the reporting point belongs to.
     - location: The reporting point's position.
     - geoidHeight: The height of the geoid above the WGS-84 ellipsoid at the point.
     - airportIDs: The OpenAIP identifiers of the airports the reporting point serves.
     - remarks: Free-form remarks.
     - createdAt: When the record was created in OpenAIP.
     - updatedAt: When the record was last changed in OpenAIP.
   */
  public init(
    id: String,
    name: String,
    isCompulsory: Bool? = nil,
    countries: [Locale.Region] = [],
    location: Location,
    geoidHeight: Measurement<UnitLength>? = nil,
    airportIDs: [String] = [],
    remarks: String? = nil,
    createdAt: Date? = nil,
    updatedAt: Date? = nil
  ) {
    self.id = id
    self.name = name
    self.isCompulsory = isCompulsory
    self.countries = countries
    self.location = location
    self.geoidHeight = geoidHeight
    self.airportIDs = airportIDs
    self.remarks = remarks
    self.createdAt = createdAt
    self.updatedAt = updatedAt
  }
}
