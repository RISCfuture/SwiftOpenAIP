public import Foundation

/// A radio navigation aid, such as a VOR, DME, or NDB.
public struct Navaid: OpenAIPRecord {

  /// The filter that narrows a Core API query for records of this type.
  public typealias Filter = NavaidFilter

  /// ``Layer/navaids``.
  public static let layer = Layer.navaids

  /// Reads navaids from JSON.
  public static let parser = RecordParser<Self>()

  /// OpenAIP's identifier for the record.
  public let id: String

  /// The name.
  public let name: String

  /// The kind of navaid.
  public let type: NavaidType?

  /// The navaid's identifier, which it transmits in Morse code.
  public let identifier: String?

  /// The countries the navaid belongs to.
  public let countries: [Locale.Region]

  /// The navaid's position, with its elevation.
  public let location: Location

  /// The height of the geoid above the reference ellipsoid at the navaid.
  public let geoidHeight: Measurement<UnitLength>?

  /// The magnetic declination at the navaid, positive east.
  public let magneticDeclination: Measurement<UnitAngle>?

  /// Whether the navaid's radials are aligned to true north rather than magnetic north.
  public let isAlignedTrueNorth: Bool?

  /// The paired DME or TACAN channel.
  public let channel: DMEChannel?

  /// The frequency, in kilohertz for an NDB and megahertz for the other types.
  public let frequency: Measurement<UnitFrequency>?

  /// The published service range.
  public let range: Measurement<UnitLength>?

  /// When the navaid is in service.
  public let hours: OperatingHours?

  /// Photos and charts of the navaid.
  public let images: [Image]

  /// Free-form remarks.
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
     - type: The kind of navaid.
     - identifier: The navaid's identifier.
     - countries: The countries the navaid belongs to.
     - location: The navaid's position, with its elevation.
     - geoidHeight: The height of the geoid at the navaid.
     - magneticDeclination: The magnetic declination at the navaid.
     - isAlignedTrueNorth: Whether the navaid is aligned to true north.
     - channel: The paired DME or TACAN channel.
     - frequency: The frequency.
     - range: The published service range.
     - hours: When the navaid is in service.
     - images: Photos and charts of the navaid.
     - remarks: Free-form remarks.
     - createdAt: When the record was created.
     - updatedAt: When the record was last changed.
   */
  public init(
    id: String,
    name: String,
    type: NavaidType? = nil,
    identifier: String? = nil,
    countries: [Locale.Region] = [],
    location: Location,
    geoidHeight: Measurement<UnitLength>? = nil,
    magneticDeclination: Measurement<UnitAngle>? = nil,
    isAlignedTrueNorth: Bool? = nil,
    channel: DMEChannel? = nil,
    frequency: Measurement<UnitFrequency>? = nil,
    range: Measurement<UnitLength>? = nil,
    hours: OperatingHours? = nil,
    images: [Image] = [],
    remarks: String? = nil,
    createdAt: Date? = nil,
    updatedAt: Date? = nil
  ) {
    self.id = id
    self.name = name
    self.type = type
    self.identifier = identifier
    self.countries = countries
    self.location = location
    self.geoidHeight = geoidHeight
    self.magneticDeclination = magneticDeclination
    self.isAlignedTrueNorth = isAlignedTrueNorth
    self.channel = channel
    self.frequency = frequency
    self.range = range
    self.hours = hours
    self.images = images
    self.remarks = remarks
    self.createdAt = createdAt
    self.updatedAt = updatedAt
  }
}
