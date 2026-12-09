extension Hotspot {

  /// How dependably a hotspot produces lift.
  public enum Reliability: Int, Sendable, Codable, CaseIterable {

    /// Lift is rarely found.
    case poor = 0

    /// Lift is sometimes found.
    case fair = 1

    /// Lift is usually found.
    case high = 2

    /// Lift is almost always found.
    case veryHigh = 3
  }

  /// How regularly a hotspot produces lift.
  public enum Occurrence: Int, Sendable, Codable, CaseIterable {

    /// Lift is released at irregular intervals.
    case irregularIntervals = 0

    /// Lift is released at scheduled intervals.
    case scheduledInterval = 1

    /// Lift is nearly constant.
    case nearlyConstant = 2
  }

  /// A kind of unpowered aircraft that a hotspot suits.
  public enum Category: Int, Sendable, Codable, CaseIterable {

    /// A sailplane.
    case glider = 0

    /// A hang glider.
    case hangGlider = 1

    /// A paraglider.
    case paraglider = 2
  }

  /// A part of the day, as used for when a hotspot works.
  public enum PartOfDay: Int, Sendable, Codable, CaseIterable {

    /// Early morning.
    case earlyMorning = 0

    /// Morning.
    case morning = 1

    /// Around noon.
    case noon = 2

    /// Afternoon.
    case afternoon = 3

    /// Evening.
    case evening = 4
  }
}
