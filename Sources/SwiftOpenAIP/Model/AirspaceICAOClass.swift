/// The ICAO class of an ``Airspace``, by its OpenAIP code.
public enum ICAOClass: Int, Sendable, Codable, CaseIterable {

  /// Class A: IFR flights only, all separated by ATC.
  case A = 0

  /// Class B: IFR and VFR flights, all separated by ATC.
  case B = 1

  /// Class C: IFR and VFR flights; IFR flights are separated from all others.
  case C = 2

  /// Class D: IFR and VFR flights; IFR flights are separated from other IFR flights.
  case D = 3

  /// Class E: IFR and VFR flights; IFR flights are separated from other IFR flights, and VFR
  /// flights need no clearance.
  case E = 4

  /// Class F: uncontrolled, with an advisory service for IFR flights.
  case F = 5

  /// Class G: uncontrolled.
  case G = 6

  /// Unclassified airspace, including special use airspace (SUA) such as restricted and
  /// danger areas.
  case unclassified = 8
}
