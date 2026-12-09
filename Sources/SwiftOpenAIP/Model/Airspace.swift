public import Foundation

/// A volume of controlled, restricted, or otherwise designated airspace.
public struct Airspace: OpenAIPRecord {

  /// The filter that narrows a Core API query for records of this type.
  public typealias Filter = AirspaceFilter

  /// ``Layer/airspaces``.
  public static let layer = Layer.airspaces

  /// Reads airspaces from JSON.
  public static let parser = RecordParser<Self>()

  /// OpenAIP's identifier for the record.
  public let id: String

  /// The name.
  public let name: String

  /// The kind of airspace. `nil` if OpenAIP's code is missing or unknown.
  public let type: AirspaceType?

  /// The ICAO class. `nil` if OpenAIP's code is missing or unknown.
  public let ICAOClass: ICAOClass?

  /// The aerial sporting or recreational activity the airspace is designated for. `nil` if
  /// OpenAIP's code is missing or unknown.
  public let activity: Activity?

  /// Whether the airspace is activated on demand.
  public let activatedOnDemand: Bool

  /// Whether the airspace is activated on request.
  public let activatedOnRequest: Bool

  /// Whether the airspace is activated by NOTAM.
  public let activatedByNOTAM: Bool

  /// Whether the airspace may be used only under a special agreement, such as club
  /// membership or a signed letter of agreement.
  public let requiresSpecialAgreement: Bool

  /// Whether the airspace is unofficial, defined by a regional or national authority (such
  /// as a natural reserve or monument) that requests pilots to comply with it.
  public let complianceRequested: Bool

  /// The airspace's lateral boundary. Exports simplify many boundaries, with fewer points than
  /// the Core API gives.
  public let boundary: Polygon

  /// The countries the airspace belongs to.
  public let countries: [Locale.Region]

  /// The ceiling. `nil` if OpenAIP's value is missing or invalid.
  public let upperLimit: VerticalLimit?

  /// The floor. `nil` if OpenAIP's value is missing or invalid.
  public let lowerLimit: VerticalLimit?

  /// The highest the ceiling may be raised to, such as by request, if the airspace has such a
  /// limit.
  public let upperLimitMaximum: VerticalLimit?

  /// The lowest the floor may be lowered to, if the airspace has such a limit.
  public let lowerLimitMinimum: VerticalLimit?

  /// The radio frequencies of the units serving the airspace.
  public let frequencies: [Frequency]

  /// The transponder codes to set in the airspace.
  public let transponderSettings: [TransponderSetting]

  /// When the airspace is active.
  public let hours: OperatingHours?

  /// When the airspace comes into effect, if it is temporary or not yet in effect.
  public let activeFrom: Date?

  /// When the airspace ceases to be in effect, if it is temporary.
  public let activeUntil: Date?

  /// Free-text remarks.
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
     - type: The kind of airspace.
     - ICAOClass: The ICAO class.
     - activity: The aerial sporting or recreational activity the airspace is designated for.
     - activatedOnDemand: Whether the airspace is activated on demand.
     - activatedOnRequest: Whether the airspace is activated on request.
     - activatedByNOTAM: Whether the airspace is activated by NOTAM.
     - requiresSpecialAgreement: Whether the airspace may be used only under a special
       agreement.
     - complianceRequested: Whether the airspace is unofficial, with compliance requested by
       an authority.
     - boundary: The airspace's lateral boundary.
     - countries: The countries the airspace belongs to.
     - upperLimit: The ceiling.
     - lowerLimit: The floor.
     - upperLimitMaximum: The highest the ceiling may be raised to.
     - lowerLimitMinimum: The lowest the floor may be lowered to.
     - frequencies: The radio frequencies of the units serving the airspace.
     - transponderSettings: The transponder codes to set in the airspace.
     - hours: When the airspace is active.
     - activeFrom: When the airspace comes into effect.
     - activeUntil: When the airspace ceases to be in effect.
     - remarks: Free-text remarks.
     - createdAt: When the record was created.
     - updatedAt: When the record was last changed.
   */
  public init(
    id: String,
    name: String,
    type: AirspaceType?,
    ICAOClass: ICAOClass?,
    activity: Activity?,
    activatedOnDemand: Bool = false,
    activatedOnRequest: Bool = false,
    activatedByNOTAM: Bool = false,
    requiresSpecialAgreement: Bool = false,
    complianceRequested: Bool = false,
    boundary: Polygon,
    countries: [Locale.Region],
    upperLimit: VerticalLimit?,
    lowerLimit: VerticalLimit?,
    upperLimitMaximum: VerticalLimit? = nil,
    lowerLimitMinimum: VerticalLimit? = nil,
    frequencies: [Frequency] = [],
    transponderSettings: [TransponderSetting] = [],
    hours: OperatingHours? = nil,
    activeFrom: Date? = nil,
    activeUntil: Date? = nil,
    remarks: String? = nil,
    createdAt: Date? = nil,
    updatedAt: Date? = nil
  ) {
    self.id = id
    self.name = name
    self.type = type
    self.ICAOClass = ICAOClass
    self.activity = activity
    self.activatedOnDemand = activatedOnDemand
    self.activatedOnRequest = activatedOnRequest
    self.activatedByNOTAM = activatedByNOTAM
    self.requiresSpecialAgreement = requiresSpecialAgreement
    self.complianceRequested = complianceRequested
    self.boundary = boundary
    self.countries = countries
    self.upperLimit = upperLimit
    self.lowerLimit = lowerLimit
    self.upperLimitMaximum = upperLimitMaximum
    self.lowerLimitMinimum = lowerLimitMinimum
    self.frequencies = frequencies
    self.transponderSettings = transponderSettings
    self.hours = hours
    self.activeFrom = activeFrom
    self.activeUntil = activeUntil
    self.remarks = remarks
    self.createdAt = createdAt
    self.updatedAt = updatedAt
  }

  /**
   The aerial sporting or recreational activity an airspace is designated for, as published
   in ENR 5.5, by its OpenAIP code.
   */
  public enum Activity: Int, Sendable, Codable, CaseIterable {

    /// No specific activity. Most airspaces have this activity.
    case none = 0

    /// Parachuting.
    case parachuting = 1

    /// Aerobatics.
    case aerobatics = 2

    /// Aeroclub flying and aerial work.
    case aeroclubAndAerialWork = 3

    /// Ultralight (ULM) flying.
    case ultralight = 4

    /// Hang gliding and paragliding.
    case hangGlidingAndParagliding = 5

    /// Model aircraft and other unmanned aircraft. OpenAIP's schema lists this code without
    /// describing it; it marks model flying fields and UAS areas.
    case unmannedAircraft = 6
  }

  /// A radio frequency of a unit serving an airspace.
  public struct Frequency: Sendable, Codable, Hashable {

    /// The frequency.
    public let value: Measurement<UnitFrequency>

    /// The name of the unit, such as `LANGEN INFORMATION`.
    public let name: String?

    /// Whether this is the airspace's primary frequency.
    public let isPrimary: Bool

    /// Free-text remarks.
    public let remarks: String?

    /**
     Creates a frequency.

     - Parameters:
       - value: The frequency.
       - name: The name of the unit.
       - isPrimary: Whether this is the airspace's primary frequency.
       - remarks: Free-text remarks.
     */
    public init(
      value: Measurement<UnitFrequency>,
      name: String? = nil,
      isPrimary: Bool = false,
      remarks: String? = nil
    ) {
      self.value = value
      self.name = name
      self.isPrimary = isPrimary
      self.remarks = remarks
    }
  }

  /// A transponder code to set in an airspace.
  public struct TransponderSetting: Sendable, Codable, Hashable {

    /// The four-digit octal transponder (squawk) code, such as `7000`.
    public let code: String

    /// Whether this is the airspace's primary code.
    public let isPrimary: Bool

    /// Free-text remarks.
    public let remarks: String?

    /**
     Creates a transponder setting.

     - Parameters:
       - code: The four-digit octal transponder (squawk) code.
       - isPrimary: Whether this is the airspace's primary code.
       - remarks: Free-text remarks.
     */
    public init(code: String, isPrimary: Bool, remarks: String? = nil) {
      self.code = code
      self.isPrimary = isPrimary
      self.remarks = remarks
    }
  }
}
