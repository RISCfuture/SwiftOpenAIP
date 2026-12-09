/// The kind of an ``Airspace``, by its OpenAIP code.
public enum AirspaceType: Int, Sendable, Codable, CaseIterable {

  /// An airspace that fits none of the other types.
  case other = 0

  /// A restricted area, where flight is restricted in accordance with certain conditions.
  case restricted = 1

  /// A danger area, where activities dangerous to flight may exist at specified times.
  case danger = 2

  /// A prohibited area, where flight is prohibited.
  case prohibited = 3

  /// A control zone (CTR), controlled airspace extending upward from the surface around an
  /// aerodrome.
  case CTR = 4

  /// A transponder mandatory zone (TMZ).
  case TMZ = 5

  /// A radio mandatory zone (RMZ).
  case RMZ = 6

  /// A terminal maneuvering area (TMA), a control area at the confluence of routes around
  /// major aerodromes.
  case TMA = 7

  /// A temporary reserved area (TRA).
  case TRA = 8

  /// A temporary segregated area (TSA).
  case TSA = 9

  /// A flight information region (FIR).
  case FIR = 10

  /// An upper flight information region (UIR).
  case UIR = 11

  /// An air defense identification zone (ADIZ).
  case ADIZ = 12

  /// An aerodrome traffic zone (ATZ).
  case ATZ = 13

  /// A military aerodrome traffic zone (MATZ).
  case MATZ = 14

  /// An airway.
  case airway = 15

  /// A military training route (MTR).
  case MTR = 16

  /// An alert area, containing a high volume of pilot training or unusual aerial activity.
  case alert = 17

  /// A warning area, containing activity hazardous to aircraft, usually over international
  /// waters.
  case warning = 18

  /// A protected area.
  case protected = 19

  /// A helicopter traffic zone (HTZ).
  case HTZ = 20

  /// A gliding sector.
  case glidingSector = 21

  /// A transponder setting area (TRP), where pilots set a designated transponder code.
  case TRP = 22

  /// A traffic information zone (TIZ).
  case TIZ = 23

  /// A traffic information area (TIA).
  case TIA = 24

  /// A military training area (MTA).
  case MTA = 25

  /// A control area (CTA).
  case CTA = 26

  /// An area control center (ACC) sector.
  case ACCSector = 27

  /// An area for aerial sporting or recreational activity, as published in ENR 5.5. The
  /// airspace's ``Airspace/activity`` says which activity.
  case aerialSportingOrRecreationalActivity = 28

  /// A low-altitude overflight restriction.
  case lowAltitudeOverflightRestriction = 29

  /// A military route (MRT).
  case MRT = 30

  /// A TSA or TRA feeding route (TFR).
  case TFR = 31

  /// A VFR sector.
  case VFRSector = 32

  /// A flight information service (FIS) sector.
  case FISSector = 33

  /// A lower traffic area (LTA).
  case LTA = 34

  /// An upper traffic area (UTA).
  case UTA = 35

  /// A military control zone (MCTR).
  case MCTR = 36
}
