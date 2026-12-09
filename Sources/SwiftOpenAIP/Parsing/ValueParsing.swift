import Foundation

/// Parses the values OpenAIP writes in its own conventions: codes, strings, and coordinates.
enum ValueParsing {
  private static let minutesPerHour: UInt8 = 60
  private static let hoursPerDay: UInt8 = 24
  private static let channelNumbers: ClosedRange<UInt8> = 1...126
  private static let latitudes = -90.0...90.0
  private static let longitudes = -180.0...180.0
  private static let positionAxes = 2

  /// The fewest positions in a closed ring: three corners and the first one repeated.
  private static let minimumRingPositions = 4

  private static let fractionalDateFormat = Date.ISO8601FormatStyle(
    includingFractionalSeconds: true
  )
  private static let wholeSecondDateFormat = Date.ISO8601FormatStyle()

  /// A date written in ISO 8601, with or without fractional seconds.
  static func date(_ text: String) -> Date? {
    (try? fractionalDateFormat.parse(text)) ?? (try? wholeSecondDateFormat.parse(text))
  }

  /// A length in an OpenAIP length unit: 0 for meters, 1 for feet, or 2 for nautical miles.
  static func length(_ value: Double, unit: Int) -> Measurement<UnitLength>? {
    UnitCode(rawValue: unit)?.length.map { Measurement(value: value, unit: $0) }
  }

  /**
   A frequency written as a decimal string, such as `122.155`, in an OpenAIP frequency unit:
   1 for kilohertz or 2 for megahertz.
   */
  static func frequency(_ text: String, unit: Int) -> Measurement<UnitFrequency>? {
    guard let frequencyUnit = FrequencyUnitCode(rawValue: unit)?.unit,
      text.wholeMatch(of: /\d+(\.\d+)?/) != nil,
      let value = Double(text)
    else { return nil }
    return Measurement(value: value, unit: frequencyUnit)
  }

  /**
   A vertical limit from its value, unit code (0 meters, 1 feet, 6 flight level), and
   reference datum code (0 ground, 1 mean sea level, 2 standard pressure).

   Meters and feet pair with ground or mean sea level, and flight levels with standard
   pressure; any other pairing is `nil`. A height of zero above the ground is ``VerticalLimit/ground``.
   */
  static func verticalLimit(value: Double, unit: Int, referenceDatum: Int) -> VerticalLimit? {
    guard let unit = UnitCode(rawValue: unit),
      let referenceDatum = ReferenceDatum(rawValue: referenceDatum)
    else { return nil }
    switch (unit, referenceDatum) {
      case (.flightLevel, .standardPressure):
        guard value >= 0, let level = UInt(exactly: value) else { return nil }
        return .flightLevel(level)
      case (_, .ground):
        guard let height = verticalLength(value, unit: unit) else { return nil }
        return value == 0 ? .ground : .height(height)
      case (_, .meanSeaLevel):
        return verticalLength(value, unit: unit).map { .altitude($0) }
      case (_, .standardPressure):
        return nil
    }
  }

  /// A height or altitude, which is in meters or feet, never nautical miles.
  private static func verticalLength(_ value: Double, unit: UnitCode) -> Measurement<UnitLength>? {
    guard unit != .nauticalMiles, let length = unit.length else { return nil }
    return Measurement(value: value, unit: length)
  }

  /// A UTC time of day written `HH:mm` or `HH:mm:ss`.
  static func timeOfDay(_ text: String) -> TimeOfDay? {
    guard let match = text.wholeMatch(of: /(\d\d):(\d\d)(?::(\d\d))?/),
      let hour = UInt8(match.1), let minute = UInt8(match.2),
      hour < hoursPerDay, minute < minutesPerHour
    else { return nil }
    let second = match.3.flatMap { UInt8($0) } ?? 0
    guard second < minutesPerHour else { return nil }
    return TimeOfDay(hour: hour, minute: minute, second: second)
  }

  /// A navaid identifier, such as `HAM`: capital letters and digits only.
  static func navaidIdentifier(_ text: String) -> String? {
    text.wholeMatch(of: /[A-Z0-9]+/) == nil ? nil : text
  }

  /// A DME channel written as its number and band, such as `85X`.
  static func channel(_ text: String) -> DMEChannel? {
    guard let match = text.wholeMatch(of: /(\d{1,3})([XY])/),
      let number = UInt8(match.1), channelNumbers.contains(number),
      let band = DMEChannel.Band(rawValue: String(match.2))
    else { return nil }
    return DMEChannel(number: number, band: band)
  }

  /// A GeoJSON position, written longitude first.
  static func location(
    _ coordinates: [Double],
    elevation: Measurement<UnitLength>? = nil
  ) -> Location? {
    guard coordinates.count == positionAxes,
      longitudes.contains(coordinates[0]), latitudes.contains(coordinates[1])
    else { return nil }
    return Location(latitudeDeg: coordinates[1], longitudeDeg: coordinates[0], elevation: elevation)
  }

  /// A closed GeoJSON linear ring: at least four positions, the last repeating the first.
  static func ring(_ positions: [[Double]]) -> [Location]? {
    guard positions.count >= minimumRingPositions, positions.first == positions.last else {
      return nil
    }
    let locations = positions.compactMap { location($0) }
    return locations.count == positions.count ? locations : nil
  }

  /// An ISO 3166-1 alpha-2 country code, or `XK` for Kosovo, which ISO has not assigned.
  static func region(_ code: String) -> Locale.Region? {
    guard code.wholeMatch(of: /[A-Z]{2}/) != nil else { return nil }
    let region = Locale.Region(code)
    return code == "XK" || Locale.Region.isoRegions.contains(region) ? region : nil
  }

  /**
   The period of a day's operating hours, from the flags and times OpenAIP writes it as.

   Each period has exactly one combination of flags and times; any other combination is
   `nil`.
   */
  static func period(
    sunrise: Bool,
    sunset: Bool,
    byNOTAM: Bool,
    start: TimeOfDay?,
    end: TimeOfDay?
  ) -> DailyHours.Period? {
    switch (sunrise, sunset, byNOTAM, start, end) {
      case let (false, false, false, start?, end?): .between(start: start, end: end)
      case (false, true, false, let start?, nil): .fromUntilSunset(start)
      case (true, false, false, nil, let end?): .sunriseUntil(end)
      case (true, true, false, nil, nil): .sunriseToSunset
      case (false, false, true, nil, nil): .byNOTAM
      case (false, false, false, nil, nil): .unspecified
      default: nil
    }
  }

  /// A number as written in the data, without a fractional part if it has none.
  static func describe(_ value: Double) -> String {
    Int(exactly: value).map(String.init) ?? String(value)
  }
}

/// OpenAIP's codes for units of length, height, and mass.
enum UnitCode: Int {
  case meters = 0
  case feet = 1
  case nauticalMiles = 2
  case flightLevel = 6
  case metricTons = 9

  /// The unit of length the code stands for, or `nil` if it is not a length.
  var length: UnitLength? {
    switch self {
      case .meters: .meters
      case .feet: .feet
      case .nauticalMiles: .nauticalMiles
      case .flightLevel, .metricTons: nil
    }
  }
}

/// OpenAIP's codes for units of frequency.
enum FrequencyUnitCode: Int {
  case kilohertz = 1
  case megahertz = 2

  /// The unit the code stands for.
  var unit: UnitFrequency {
    switch self {
      case .kilohertz: .kilohertz
      case .megahertz: .megahertz
    }
  }
}

/// OpenAIP's codes for the reference a height or altitude is measured from.
enum ReferenceDatum: Int {
  case ground = 0
  case meanSeaLevel = 1
  case standardPressure = 2
}
