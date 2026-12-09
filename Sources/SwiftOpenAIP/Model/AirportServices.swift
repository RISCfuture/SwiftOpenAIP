extension Airport {

  /// The services available at an ``Airport``.
  public struct Services: Sendable, Codable, Hashable {

    /// The fuels for sale.
    public let fuelTypes: Set<FuelType>

    /// The electric-aircraft charging connectors.
    public let chargingStations: Set<ChargingStation>

    /// The ways gliders can be launched.
    public let gliderTowing: Set<GliderTowing>

    /// The aircraft handling services.
    public let handlingFacilities: Set<HandlingFacility>

    /// The services for passengers and crew.
    public let passengerFacilities: Set<PassengerFacility>

    /**
     Creates a set of services. With no arguments, no services are available.

     - Parameters:
       - fuelTypes: The fuels for sale.
       - chargingStations: The electric-aircraft charging connectors.
       - gliderTowing: The ways gliders can be launched.
       - handlingFacilities: The aircraft handling services.
       - passengerFacilities: The services for passengers and crew.
     */
    public init(
      fuelTypes: Set<FuelType> = [],
      chargingStations: Set<ChargingStation> = [],
      gliderTowing: Set<GliderTowing> = [],
      handlingFacilities: Set<HandlingFacility> = [],
      passengerFacilities: Set<PassengerFacility> = []
    ) {
      self.fuelTypes = fuelTypes
      self.chargingStations = chargingStations
      self.gliderTowing = gliderTowing
      self.handlingFacilities = handlingFacilities
      self.passengerFacilities = passengerFacilities
    }
  }

  /// A fuel for sale at an airport.
  public enum FuelType: Int, Sendable, Codable, CaseIterable {

    /// Super Plus automotive gasoline (mogas).
    case superPlus = 0

    /// Aviation gasoline, usually 100LL.
    case AVGAS = 1

    /// Jet A kerosene.
    case jetA = 2

    /// Jet A-1 kerosene.
    case jetA1 = 3

    /// Jet B wide-cut kerosene.
    case jetB = 4

    /// Diesel.
    case diesel = 5

    /// Unleaded aviation gasoline with a motor octane number of 91.
    case AVGAS_UL91 = 6
  }

  /// An electric-aircraft charging connector at an airport.
  public enum ChargingStation: Int, Sendable, Codable, CaseIterable {

    /// A CCS-E connector.
    case CCS_E = 0

    /// A Combined Charging System type 1 connector.
    case CCS1 = 1

    /// A Combined Charging System type 2 connector.
    case CCS2 = 2
  }

  /// A way gliders can be launched at an airport.
  public enum GliderTowing: Int, Sendable, Codable, CaseIterable {

    /// Self-launching gliders under their own power.
    case selfLaunch = 0

    /// A winch launch.
    case winch = 1

    /// An aerotow behind a tow plane.
    case aerotow = 2

    /// An auto-tow behind a ground vehicle.
    case autoTow = 3

    /// A bungee launch.
    case bungee = 4

    /// A gravity-powered launch, such as down a slope.
    case gravityPowered = 5
  }

  /// An aircraft handling service at an airport.
  public enum HandlingFacility: Int, Sendable, Codable, CaseIterable {

    /// Cargo handling.
    case cargoHandling = 0

    /// De-icing.
    case deIcing = 1

    /// Aircraft maintenance.
    case maintenance = 2

    /// Security.
    case security = 3

    /// Shelter, such as hangars.
    case shelter = 4
  }

  /// A service for passengers and crew at an airport.
  public enum PassengerFacility: Int, Sendable, Codable, CaseIterable {

    /// A bank office.
    case bankOffice = 0

    /// A post office.
    case postOffice = 1

    /// Customs.
    case customs = 2

    /// Lodging.
    case lodging = 3

    /// A medical facility.
    case medicalFacility = 4

    /// A restaurant.
    case restaurant = 5

    /// Sanitation, such as toilets and showers.
    case sanitation = 6

    /// Ground transportation.
    case transportation = 7

    /// A laundry service.
    case laundryService = 8

    /// Camping.
    case camping = 9
  }
}
