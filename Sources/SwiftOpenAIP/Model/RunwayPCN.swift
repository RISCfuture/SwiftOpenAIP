extension Runway {

  /**
   An ICAO pavement classification number, such as `40/F/A/W/T`, which rates a pavement's
   bearing strength.

   An aircraft may use the pavement without restriction if its aircraft classification number
   (ACN) is no greater than the PCN's ``number``.
   */
  public struct PCN: Sendable, Codable, Hashable {

    /// The bearing strength, from 1 to 200.
    public let number: UInt8

    /// The kind of pavement the number was computed for.
    public let pavementType: PavementType

    /// The strength of the ground beneath the pavement.
    public let subgradeStrength: SubgradeStrength

    /// The highest tire pressure the pavement supports.
    public let tirePressure: TirePressure

    /// How the number was determined.
    public let evaluation: Evaluation

    /**
     Creates a pavement classification number.

     - Parameters:
       - number: The bearing strength, from 1 to 200.
       - pavementType: The kind of pavement the number was computed for.
       - subgradeStrength: The strength of the ground beneath the pavement.
       - tirePressure: The highest tire pressure the pavement supports.
       - evaluation: How the number was determined.
     */
    public init(
      number: UInt8,
      pavementType: PavementType,
      subgradeStrength: SubgradeStrength,
      tirePressure: TirePressure,
      evaluation: Evaluation
    ) {
      self.number = number
      self.pavementType = pavementType
      self.subgradeStrength = subgradeStrength
      self.tirePressure = tirePressure
      self.evaluation = evaluation
    }

    /// The kind of pavement a PCN was computed for.
    public enum PavementType: String, Sendable, Codable, CaseIterable {

      /// Rigid pavement, such as concrete.
      case rigid = "R"

      /// Flexible pavement, such as asphalt.
      case flexible = "F"
    }

    /// The strength of the ground beneath a pavement, by its California bearing ratio (CBR)
    /// for flexible pavement or its modulus of subgrade reaction (k) for rigid pavement.
    public enum SubgradeStrength: String, Sendable, Codable, CaseIterable {

      /// High strength: CBR over 13, or k over 120 MN/m³.
      case high = "A"

      /// Medium strength: CBR 8 to 13, or k 60 to 120 MN/m³.
      case medium = "B"

      /// Low strength: CBR 4 to 8, or k 25 to 60 MN/m³.
      case low = "C"

      /// Ultra-low strength: CBR under 4, or k under 25 MN/m³.
      case ultraLow = "D"
    }

    /// The highest tire pressure a pavement supports.
    public enum TirePressure: String, Sendable, Codable, CaseIterable {

      /// No limit.
      case unlimited = "W"

      /// Up to 1.75 MPa.
      case high = "X"

      /// Up to 1.25 MPa.
      case medium = "Y"

      /// Up to 0.50 MPa.
      case low = "Z"
    }

    /// How a PCN was determined.
    public enum Evaluation: String, Sendable, Codable, CaseIterable {

      /// A technical evaluation of the pavement.
      case technical = "T"

      /// Experience of the aircraft that use the pavement.
      case usingAircraft = "U"
    }
  }
}
