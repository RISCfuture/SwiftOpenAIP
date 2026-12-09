public import Foundation

/// An airfield for radio-controlled model aircraft.
public struct RCAirfield: OpenAIPRecord {

  /// The filter that narrows a Core API query for records of this type.
  public typealias Filter = RCAirfieldFilter

  /// ``Layer/RCAirfields``.
  public static let layer = Layer.RCAirfields

  /// Reads RC airfields from JSON.
  public static let parser = RecordParser<Self>()

  /// OpenAIP's identifier for the record.
  public let id: String

  /// The name.
  public let name: String

  /// The airfield's position, with its elevation.
  public let location: Location

  /// The height of the geoid above the reference ellipsoid at the airfield.
  public let geoidHeight: Measurement<UnitLength>?

  /// The countries the airfield is in.
  public let countries: [Locale.Region]

  /// The club or organization that operates the airfield.
  public let operatorName: String?

  /// Whether electric-powered model aircraft may fly here.
  public let allowsElectric: Bool

  /// Whether model aircraft with combustion engines may fly here.
  public let allowsCombustion: Bool

  /// Whether model aircraft with turbine engines may fly here.
  public let allowsTurbine: Bool

  /// The highest altitude model aircraft may fly to, if OpenAIP records one.
  public let permittedAltitude: VerticalLimit?

  /// When the airfield may be used, if OpenAIP records it.
  public let hours: OperatingHours?

  /// The airfield's website, as written in the data. It may lack a URL scheme.
  public let website: String?

  /// Free-form remarks.
  public let remarks: String?

  /// Photos of the airfield.
  public let images: [Image]

  /// The identifier of the OpenStreetMap element the record was imported from.
  public let OSMID: UInt64?

  /**
   The tags of the OpenStreetMap element the record was imported from.

   A tag whose value is an object of strings is kept as that object's compact
   JSON text.
   */
  public let OSMTags: [String: String]

  /// When the record was last synchronized with OpenStreetMap.
  public let OSMUpdatedAt: Date?

  /// When the record was created.
  public let createdAt: Date?

  /// When the record was last changed.
  public let updatedAt: Date?

  /**
   Creates a record.

   - Parameters:
     - id: OpenAIP's identifier for the record.
     - name: The name.
     - location: The airfield's position, with its elevation.
     - geoidHeight: The height of the geoid above the reference ellipsoid.
     - countries: The countries the airfield is in.
     - operatorName: The club or organization that operates the airfield.
     - allowsElectric: Whether electric-powered model aircraft may fly here.
     - allowsCombustion: Whether model aircraft with combustion engines may fly here.
     - allowsTurbine: Whether model aircraft with turbine engines may fly here.
     - permittedAltitude: The highest altitude model aircraft may fly to.
     - hours: When the airfield may be used.
     - website: The airfield's website.
     - remarks: Free-form remarks.
     - images: Photos of the airfield.
     - OSMID: The identifier of the OpenStreetMap element the record was imported from.
     - OSMTags: The tags of that OpenStreetMap element.
     - OSMUpdatedAt: When the record was last synchronized with OpenStreetMap.
     - createdAt: When the record was created.
     - updatedAt: When the record was last changed.
   */
  public init(
    id: String,
    name: String,
    location: Location,
    geoidHeight: Measurement<UnitLength>? = nil,
    countries: [Locale.Region] = [],
    operatorName: String? = nil,
    allowsElectric: Bool = false,
    allowsCombustion: Bool = false,
    allowsTurbine: Bool = false,
    permittedAltitude: VerticalLimit? = nil,
    hours: OperatingHours? = nil,
    website: String? = nil,
    remarks: String? = nil,
    images: [Image] = [],
    OSMID: UInt64? = nil,
    OSMTags: [String: String] = [:],
    OSMUpdatedAt: Date? = nil,
    createdAt: Date? = nil,
    updatedAt: Date? = nil
  ) {
    self.id = id
    self.name = name
    self.location = location
    self.geoidHeight = geoidHeight
    self.countries = countries
    self.operatorName = operatorName
    self.allowsElectric = allowsElectric
    self.allowsCombustion = allowsCombustion
    self.allowsTurbine = allowsTurbine
    self.permittedAltitude = permittedAltitude
    self.hours = hours
    self.website = website
    self.remarks = remarks
    self.images = images
    self.OSMID = OSMID
    self.OSMTags = OSMTags
    self.OSMUpdatedAt = OSMUpdatedAt
    self.createdAt = createdAt
    self.updatedAt = updatedAt
  }
}
