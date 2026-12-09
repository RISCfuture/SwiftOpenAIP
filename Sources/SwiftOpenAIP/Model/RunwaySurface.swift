public import Foundation

extension Runway {

  /// A runway's surface: what it is made of, its condition, and its strength.
  public struct Surface: Sendable, Codable, Hashable {

    /// The materials the surface is made of.
    public let composition: Set<Composition>

    /// The surface's main material. `nil` if its code is one this library doesn't know.
    public let mainComposite: Composition?

    /// The surface's condition. `nil` if its code is one this library doesn't know.
    public let condition: Condition?

    /// The heaviest aircraft permitted on the runway, by maximum takeoff mass.
    public let MTOW: Measurement<UnitMass>?

    /// The pavement classification number, which rates the pavement's strength.
    public let PCN: Runway.PCN?

    /// Free-text remarks.
    public let remarks: String?

    /**
     Creates a surface.

     - Parameters:
       - composition: The materials the surface is made of.
       - mainComposite: The surface's main material.
       - condition: The surface's condition.
       - MTOW: The heaviest aircraft permitted on the runway, by maximum takeoff mass.
       - PCN: The pavement classification number.
       - remarks: Free-text remarks.
     */
    public init(
      composition: Set<Composition>,
      mainComposite: Composition?,
      condition: Condition?,
      MTOW: Measurement<UnitMass>? = nil,
      PCN: Runway.PCN? = nil,
      remarks: String? = nil
    ) {
      self.composition = composition
      self.mainComposite = mainComposite
      self.condition = condition
      self.MTOW = MTOW
      self.PCN = PCN
      self.remarks = remarks
    }

    /// A runway surface material.
    public enum Composition: Int, Sendable, Codable, CaseIterable {

      /// Asphalt.
      case asphalt = 0

      /// Concrete.
      case concrete = 1

      /// Grass.
      case grass = 2

      /// Sand.
      case sand = 3

      /// Water.
      case water = 4

      /// Bituminous tar or asphalt (“earth cement”).
      case bituminous = 5

      /// Brick.
      case brick = 6

      /// Macadam or tarmac: water-bound crushed rock.
      case macadam = 7

      /// Stone.
      case stone = 8

      /// Coral.
      case coral = 9

      /// Clay.
      case clay = 10

      /// Laterite, a high-iron clay formed in tropical areas.
      case laterite = 11

      /// Gravel.
      case gravel = 12

      /// Earth.
      case earth = 13

      /// Ice.
      case ice = 14

      /// Snow.
      case snow = 15

      /// A protective laminate, usually made of rubber.
      case protectiveLaminate = 16

      /// Metal.
      case metal = 17

      /// A portable landing mat, usually made of aluminium.
      case landingMat = 18

      /// Pierced steel planking.
      case piercedSteelPlanking = 19

      /// Wood.
      case wood = 20

      /// A non-bituminous mix.
      case nonBituminousMix = 21

      /// A material the data source does not know.
      case unknown = 22
    }

    /// The condition of a runway surface.
    public enum Condition: Int, Sendable, Codable, CaseIterable {

      /// Good.
      case good = 0

      /// Fair.
      case fair = 1

      /// Poor.
      case poor = 2

      /// Unsafe.
      case unsafe = 3

      /// Deformed.
      case deformed = 4

      /// A condition the data source does not know.
      case unknown = 5
    }
  }
}
