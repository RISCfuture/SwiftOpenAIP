/// The kind of aerodrome an ``Airport`` record describes.
public enum AirportType: Int, Sendable, Codable, CaseIterable {

  /// A civil or military airport.
  case airport = 0

  /// A glider site.
  case gliderSite = 1

  /// A civil airfield.
  case civilAirfield = 2

  /// An international airport.
  case internationalAirport = 3

  /// A military heliport.
  case militaryHeliport = 4

  /// A military aerodrome.
  case militaryAerodrome = 5

  /// An ultralight flying site.
  case ultralightSite = 6

  /// A civil heliport.
  case civilHeliport = 7

  /// A closed aerodrome.
  case closedAerodrome = 8

  /// An airport or airfield with instrument flight procedures.
  case IFRAirfield = 9

  /// A water aerodrome, for seaplanes.
  case waterAirfield = 10

  /// A landing strip.
  case landingStrip = 11

  /// An agricultural landing strip.
  case agriculturalLandingStrip = 12

  /// An altiport: a mountain aerodrome, usually with a steeply sloped runway.
  case altiport = 13
}
