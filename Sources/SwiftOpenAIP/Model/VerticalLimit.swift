public import Foundation

/**
 An upper or lower vertical limit, such as an airspace's floor or ceiling.

 OpenAIP writes a limit as a value, a unit (meters, feet, or flight level), and a reference
 datum (ground, mean sea level, or standard pressure). Meters and feet are measured from the
 ground or from mean sea level; flight levels are measured from the standard pressure datum.
 */
public enum VerticalLimit: Sendable, Codable, Hashable {

  /// The ground or water surface.
  case ground

  /// A height above the ground or water surface.
  case height(Measurement<UnitLength>)

  /// An altitude above mean sea level.
  case altitude(Measurement<UnitLength>)

  /// A pressure altitude, in hundreds of feet, referenced to the standard pressure of 1013.25 hPa.
  case flightLevel(UInt)
}
