public import Foundation

/**
 An airport, heliport, glider site, or other aerodrome.

 Airports are in the `apt` layer. Besides its location and identifiers, an airport carries its
 radio frequencies, runways, operating hours, services, and telephone numbers.
 */
public struct Airport: OpenAIPRecord {

  /// The filter that narrows a Core API query for records of this type.
  public typealias Filter = AirportFilter

  /// ``Layer/airports``.
  public static let layer = Layer.airports

  /// Reads airports from JSON.
  public static let parser = RecordParser<Self>()

  /// OpenAIP's identifier for the record.
  public let id: String

  /// The name.
  public let name: String

  /// The four-letter ICAO location indicator, such as `LSZH`.
  public let ICAOCode: String?

  /// The three-letter IATA airport code, such as `ZRH`.
  public let IATACode: String?

  /// Another identifier, such as a national location identifier.
  public let alternateIdentifier: String?

  /// The kind of aerodrome. `nil` if not given or its code is one this library doesn't know.
  public let type: AirportType?

  /// The countries the airport is in.
  public let countries: [Locale.Region]

  /// The airport's reference point, with its elevation.
  public let location: Location

  /// The height of the geoid above the WGS-84 ellipsoid at the airport.
  public let geoidHeight: Measurement<UnitLength>?

  /// The kinds of traffic the airport accepts.
  public let trafficTypes: Set<TrafficType>

  /// The magnetic variation at the airport, positive east.
  public let magneticDeclination: Measurement<UnitAngle>?

  /// Whether prior permission is required to use the airport.
  public let requiresPPR: Bool

  /// Whether the airport is private.
  public let isPrivate: Bool

  /// Whether parachuting takes place at the airport.
  public let hasSkydiveActivity: Bool

  /// Whether gliders may only launch by winch.
  public let isWinchOnly: Bool

  /// The services available at the airport.
  public let services: Services

  /// The airport's radio frequencies.
  public let frequencies: [Frequency]

  /// The airport's runways, each listed once per direction.
  public let runways: [Runway]

  /// When the airport is open.
  public let hours: OperatingHours?

  /// Contact details, such as an operator's name or email address.
  public let contact: String?

  /// Telephone numbers for services at the airport.
  public let telephoneServices: [TelephoneService]

  /// Images of the airport, such as aerodrome charts or photographs.
  public let images: [Image]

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
     - ICAOCode: The four-letter ICAO location indicator, such as `LSZH`.
     - IATACode: The three-letter IATA airport code, such as `ZRH`.
     - alternateIdentifier: Another identifier, such as a national location identifier.
     - type: The kind of aerodrome.
     - countries: The countries the airport is in.
     - location: The airport's reference point, with its elevation.
     - geoidHeight: The height of the geoid above the WGS-84 ellipsoid at the airport.
     - trafficTypes: The kinds of traffic the airport accepts.
     - magneticDeclination: The magnetic variation at the airport, positive east.
     - requiresPPR: Whether prior permission is required to use the airport.
     - isPrivate: Whether the airport is private.
     - hasSkydiveActivity: Whether parachuting takes place at the airport.
     - isWinchOnly: Whether gliders may only launch by winch.
     - services: The services available at the airport.
     - frequencies: The airport's radio frequencies.
     - runways: The airport's runways, each listed once per direction.
     - hours: When the airport is open.
     - contact: Contact details, such as an operator's name or email address.
     - telephoneServices: Telephone numbers for services at the airport.
     - images: Images of the airport, such as aerodrome charts or photographs.
     - remarks: Free-text remarks.
     - createdAt: When the record was created.
     - updatedAt: When the record was last changed.
   */
  public init(
    id: String,
    name: String,
    ICAOCode: String? = nil,
    IATACode: String? = nil,
    alternateIdentifier: String? = nil,
    type: AirportType?,
    countries: [Locale.Region],
    location: Location,
    geoidHeight: Measurement<UnitLength>? = nil,
    trafficTypes: Set<TrafficType>,
    magneticDeclination: Measurement<UnitAngle>? = nil,
    requiresPPR: Bool = false,
    isPrivate: Bool = false,
    hasSkydiveActivity: Bool = false,
    isWinchOnly: Bool = false,
    services: Services = .init(),
    frequencies: [Frequency] = [],
    runways: [Runway] = [],
    hours: OperatingHours? = nil,
    contact: String? = nil,
    telephoneServices: [TelephoneService] = [],
    images: [Image] = [],
    remarks: String? = nil,
    createdAt: Date? = nil,
    updatedAt: Date? = nil
  ) {
    self.id = id
    self.name = name
    self.ICAOCode = ICAOCode
    self.IATACode = IATACode
    self.alternateIdentifier = alternateIdentifier
    self.type = type
    self.countries = countries
    self.location = location
    self.geoidHeight = geoidHeight
    self.trafficTypes = trafficTypes
    self.magneticDeclination = magneticDeclination
    self.requiresPPR = requiresPPR
    self.isPrivate = isPrivate
    self.hasSkydiveActivity = hasSkydiveActivity
    self.isWinchOnly = isWinchOnly
    self.services = services
    self.frequencies = frequencies
    self.runways = runways
    self.hours = hours
    self.contact = contact
    self.telephoneServices = telephoneServices
    self.images = images
    self.remarks = remarks
    self.createdAt = createdAt
    self.updatedAt = updatedAt
  }

  /// The flight rules an airport accepts traffic under.
  public enum TrafficType: Int, Sendable, Codable, CaseIterable {

    /// Visual flight rules.
    case VFR = 0

    /// Instrument flight rules.
    case IFR = 1
  }

  /// A telephone number for a service at an airport.
  public struct TelephoneService: Sendable, Codable, Hashable {

    /// The service, such as “Tower” or “Fuel”.
    public let name: String

    /// The telephone number, as written in the data.
    public let phoneNumber: String

    /// Free-text remarks.
    public let remarks: String?

    /**
     Creates a telephone service.

     - Parameters:
       - name: The service, such as “Tower” or “Fuel”.
       - phoneNumber: The telephone number, as written in the data.
       - remarks: Free-text remarks.
     */
    public init(name: String, phoneNumber: String, remarks: String? = nil) {
      self.name = name
      self.phoneNumber = phoneNumber
      self.remarks = remarks
    }
  }
}
