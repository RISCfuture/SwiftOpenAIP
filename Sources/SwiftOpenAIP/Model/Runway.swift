public import Foundation

/**
 One direction of a runway at an ``Airport``.

 OpenAIP lists each runway once per direction it can be used in, so a runway 09/27 appears as
 two `Runway` values, with designators `09` and `27`.
 */
public struct Runway: Sendable, Codable, Hashable {

  /// The runway direction's designator, such as `09` or `27L`.
  public let designator: String

  /// The true heading of the runway direction.
  public let trueHeading: Measurement<UnitAngle>

  /// Whether the designator is based on true rather than magnetic north.
  public let isAlignedTrueNorth: Bool

  /// Whether the runway is open. `nil` if its code is one this library doesn't know.
  public let operations: Operations?

  /// Whether this is the airport's main runway.
  public let isMain: Bool

  /// The direction of the traffic circuit. `nil` if not published or its code is one this
  /// library doesn't know.
  public let turnDirection: TurnDirection?

  /// Whether the runway direction may be used only for landing.
  public let isLandingOnly: Bool

  /// Whether the runway direction may be used only for takeoff.
  public let isTakeoffOnly: Bool

  /// The runway's surface.
  public let surface: Surface

  /// The runway's length. `nil` if unknown.
  public let length: Measurement<UnitLength>?

  /// The runway's width. `nil` if unknown.
  public let width: Measurement<UnitLength>?

  /// The distances declared for takeoff and landing.
  public let declaredDistances: DeclaredDistances

  /// The location of the threshold, with its elevation.
  public let threshold: Location?

  /// The only aircraft that may use the runway. Any aircraft may use the runway if empty.
  public let exclusiveAircraftTypes: Set<AircraftType>

  /// Whether pilots can turn on the runway lights by radio.
  public let hasPilotControlledLighting: Bool

  /// The runway's lighting.
  public let lightingSystems: Set<LightingSystem>

  /// The visual approach slope aids serving the runway direction.
  public let visualApproachAids: Set<VisualApproachAid>

  /// The radio aids serving instrument approaches to the runway direction.
  public let instrumentApproachAids: [InstrumentApproachAid]

  /// Free-text remarks.
  public let remarks: String?

  /**
   Creates a runway direction.

   - Parameters:
     - designator: The runway direction's designator, such as `09` or `27L`.
     - trueHeading: The true heading of the runway direction.
     - isAlignedTrueNorth: Whether the designator is based on true rather than magnetic north.
     - operations: Whether the runway is open.
     - isMain: Whether this is the airport's main runway.
     - turnDirection: The direction of the traffic circuit.
     - isLandingOnly: Whether the runway direction may be used only for landing.
     - isTakeoffOnly: Whether the runway direction may be used only for takeoff.
     - surface: The runway's surface.
     - length: The runway's length.
     - width: The runway's width.
     - declaredDistances: The distances declared for takeoff and landing.
     - threshold: The location of the threshold, with its elevation.
     - exclusiveAircraftTypes: The only aircraft that may use the runway.
     - hasPilotControlledLighting: Whether pilots can turn on the runway lights by radio.
     - lightingSystems: The runway's lighting.
     - visualApproachAids: The visual approach slope aids serving the runway direction.
     - instrumentApproachAids: The radio aids serving instrument approaches to the runway direction.
     - remarks: Free-text remarks.
   */
  public init(
    designator: String,
    trueHeading: Measurement<UnitAngle>,
    isAlignedTrueNorth: Bool = false,
    operations: Operations?,
    isMain: Bool,
    turnDirection: TurnDirection? = nil,
    isLandingOnly: Bool = false,
    isTakeoffOnly: Bool = false,
    surface: Surface,
    length: Measurement<UnitLength>?,
    width: Measurement<UnitLength>?,
    declaredDistances: DeclaredDistances = .init(),
    threshold: Location? = nil,
    exclusiveAircraftTypes: Set<AircraftType> = [],
    hasPilotControlledLighting: Bool = false,
    lightingSystems: Set<LightingSystem> = [],
    visualApproachAids: Set<VisualApproachAid> = [],
    instrumentApproachAids: [InstrumentApproachAid] = [],
    remarks: String? = nil
  ) {
    self.designator = designator
    self.trueHeading = trueHeading
    self.isAlignedTrueNorth = isAlignedTrueNorth
    self.operations = operations
    self.isMain = isMain
    self.turnDirection = turnDirection
    self.isLandingOnly = isLandingOnly
    self.isTakeoffOnly = isTakeoffOnly
    self.surface = surface
    self.length = length
    self.width = width
    self.declaredDistances = declaredDistances
    self.threshold = threshold
    self.exclusiveAircraftTypes = exclusiveAircraftTypes
    self.hasPilotControlledLighting = hasPilotControlledLighting
    self.lightingSystems = lightingSystems
    self.visualApproachAids = visualApproachAids
    self.instrumentApproachAids = instrumentApproachAids
    self.remarks = remarks
  }

  /// Whether a runway is open.
  public enum Operations: Int, Sendable, Codable, CaseIterable {

    /// The runway is in use.
    case active = 0

    /// The runway is closed for now.
    case temporarilyClosed = 1

    /// The runway is closed.
    case closed = 2
  }

  /// The direction of the traffic circuit for a runway direction.
  public enum TurnDirection: Int, Sendable, Codable, CaseIterable {

    /// Right-hand traffic.
    case right = 0

    /// Left-hand traffic.
    case left = 1

    /// Either direction.
    case both = 2
  }

  /// A kind of aircraft a runway can be reserved for.
  public enum AircraftType: Int, Sendable, Codable, CaseIterable {

    /// A single-engine piston aircraft.
    case singleEnginePiston = 0

    /// A single-engine turbine aircraft.
    case singleEngineTurbine = 1

    /// A multi-engine piston aircraft.
    case multiEnginePiston = 2

    /// A multi-engine aircraft.
    case multiEngine = 3

    /// A high-performance aircraft.
    case highPerformance = 4

    /// A touring motor glider.
    case touringMotorGlider = 5

    /// An experimental aircraft.
    case experimental = 6

    /// A very light aircraft.
    case veryLight = 7

    /// A glider.
    case glider = 8

    /// A light-sport aircraft.
    case lightSport = 9

    /// An ultralight aircraft.
    case ultralight = 10

    /// A hang glider.
    case hangGlider = 11

    /// A paraglider.
    case paraglider = 12

    /// A balloon.
    case balloon = 13
  }

  /// A runway lighting system.
  public enum LightingSystem: Int, Sendable, Codable, CaseIterable {

    /// Runway end identifier lights (REIL).
    case runwayEndIdentifier = 0

    /// Runway end lights.
    case runwayEnd = 1

    /// Runway edge lights.
    case runwayEdge = 2

    /// Runway centerline lights.
    case runwayCenterline = 3

    /// Touchdown zone lights.
    case touchdownZone = 4

    /// Taxiway centerline lead-off lights.
    case taxiwayLeadOff = 5

    /// Taxiway centerline lead-on lights.
    case taxiwayLeadOn = 6

    /// Land and hold short lights.
    case landAndHoldShort = 7

    /// An approach lighting system.
    case approach = 8

    /// Threshold lights.
    case threshold = 9
  }

  /// A visual approach slope aid.
  public enum VisualApproachAid: Int, Sendable, Codable, CaseIterable {

    /// A visual approach slope indicator.
    case VASI = 0

    /// A precision approach path indicator.
    case PAPI = 1

    /// A tri-color visual approach slope indicator.
    case triColorVASI = 2

    /// A pulsating visual approach slope indicator.
    case pulsatingVASI = 3

    /// An alignment of elements system.
    case alignmentOfElements = 4
  }

  /**
   The distances declared for a runway direction.

   Each distance is `nil` if it is not published.
   */
  public struct DeclaredDistances: Sendable, Codable, Hashable {

    /// Takeoff run available.
    public let TORA: Measurement<UnitLength>?

    /// Takeoff distance available.
    public let TODA: Measurement<UnitLength>?

    /// Accelerate-stop distance available.
    public let ASDA: Measurement<UnitLength>?

    /// Landing distance available.
    public let LDA: Measurement<UnitLength>?

    /**
     Creates declared distances. With no arguments, none are published.

     - Parameters:
       - TORA: Takeoff run available.
       - TODA: Takeoff distance available.
       - ASDA: Accelerate-stop distance available.
       - LDA: Landing distance available.
     */
    public init(
      TORA: Measurement<UnitLength>? = nil,
      TODA: Measurement<UnitLength>? = nil,
      ASDA: Measurement<UnitLength>? = nil,
      LDA: Measurement<UnitLength>? = nil
    ) {
      self.TORA = TORA
      self.TODA = TODA
      self.ASDA = ASDA
      self.LDA = LDA
    }
  }
}
