public import Foundation

extension Airport {

  /// A radio frequency for a service at an airport.
  public struct Frequency: Sendable, Codable, Hashable {

    /// The frequency.
    public let frequency: Measurement<UnitFrequency>

    /// The service on the frequency. `nil` if its code is one this library doesn't know.
    public let type: FrequencyType?

    /// The station's name or call sign, such as “Zurich Tower”.
    public let name: String?

    /// Whether this is the airport's primary frequency.
    public let isPrimary: Bool

    /// Whether the frequency is for public use.
    public let isPublicUse: Bool

    /// Free-text remarks.
    public let remarks: String?

    /**
     Creates a frequency.

     - Parameters:
       - frequency: The frequency.
       - type: The service on the frequency.
       - name: The station's name or call sign.
       - isPrimary: Whether this is the airport's primary frequency.
       - isPublicUse: Whether the frequency is for public use.
       - remarks: Free-text remarks.
     */
    public init(
      frequency: Measurement<UnitFrequency>,
      type: FrequencyType?,
      name: String? = nil,
      isPrimary: Bool = false,
      isPublicUse: Bool = true,
      remarks: String? = nil
    ) {
      self.frequency = frequency
      self.type = type
      self.name = name
      self.isPrimary = isPrimary
      self.isPublicUse = isPublicUse
      self.remarks = remarks
    }

    /// The service on an airport frequency.
    public enum FrequencyType: Int, Sendable, Codable, CaseIterable {

      /// Approach control.
      case approach = 0

      /// Apron control.
      case apron = 1

      /// Arrival control.
      case arrival = 2

      /// Area control center.
      case center = 3

      /// Common traffic advisory frequency.
      case CTAF = 4

      /// Delivery, such as clearance or start-up delivery.
      case delivery = 5

      /// Departure control.
      case departure = 6

      /// Flight information service.
      case FIS = 7

      /// Gliding.
      case gliding = 8

      /// Ground control.
      case ground = 9

      /// Information.
      case information = 10

      /// Multicom, for air-to-air communication where no other service is available.
      case multicom = 11

      /// Unicom, an advisory station that isn't air traffic control.
      case unicom = 12

      /// Radar.
      case radar = 13

      /// Tower.
      case tower = 14

      /// Automatic terminal information service.
      case ATIS = 15

      /// A radio station, such as an aerodrome's air-to-ground service.
      case radio = 16

      /// A service not otherwise listed.
      case other = 17

      /// Airmen's meteorological information.
      case AIRMET = 18

      /// Automated weather observing system.
      case AWOS = 19

      /// Pilot-controlled lighting.
      case lights = 20

      /// Meteorological information for aircraft in flight.
      case VOLMET = 21

      /// Aerodrome flight information service.
      case AFIS = 22

      /// Automated surface observing system.
      case ASOS = 23

      /// Automated weather information service.
      case AWIS = 24

      /// Emergency.
      case emergency = 25

      /// Clearance delivery.
      case clearanceDelivery = 26

      /// A remote communications outlet.
      case remoteCommunicationsOutlet = 27

      /// A ground communications outlet.
      case groundCommunicationsOutlet = 28

      /// A flight service station.
      case flightServiceStation = 29

      /// Class C airspace.
      case classC = 30

      /// Class B airspace.
      case classB = 31

      /// VFR advisory service.
      case VFRAdvisory = 32

      /// Terminal radar service area.
      case TRSA = 33
    }
  }
}
