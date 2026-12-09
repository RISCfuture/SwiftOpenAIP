import Foundation

/// Builders for the values several layers share. Each reports what it rejects.
extension RecordContext {
  private static let pointType = "Point"
  private static let polygonType = "Polygon"

  private static func field(_ name: String, in path: String?) -> String {
    path.map { "\($0).\(name)" } ?? name
  }

  /**
   A `Point` geometry as a location, with its elevation.

   - Parameters:
     - geometry: The `geometry` object. If it is missing, it is reported.
     - elevation: The `elevation` object, which is omitted if invalid.
     - path: The path of the object holding `geometry` and `elevation`, such as
       `runways.thresholdLocation`, or `nil` for the record itself.
   */
  func location(
    _ geometry: RawPointGeometry?,
    elevation: RawElevation?,
    in path: String? = nil
  ) -> Location? {
    let field = { (name: String) in Self.field(name, in: path) }
    guard let geometry = required(geometry, field: field("geometry")),
      geometryType(geometry.type, is: Self.pointType, field: field("geometry.type"))
    else { return nil }
    guard let coordinates = required(geometry.coordinates, field: field("geometry.coordinates"))
    else { return nil }
    return code(coordinates, field: field("geometry.coordinates")) {
      ValueParsing.location($0, elevation: self.elevation(elevation, in: path))
    }
  }

  /// A `Polygon` geometry. If it is missing, it is reported.
  func polygon(_ geometry: RawPolygonGeometry?) -> Polygon? {
    guard let geometry = required(geometry, field: "geometry"),
      geometryType(geometry.type, is: Self.polygonType, field: "geometry.type")
    else { return nil }
    guard let coordinates = required(geometry.coordinates, field: "geometry.coordinates") else {
      return nil
    }
    var rings = [[Location]]()
    for (index, positions) in coordinates.enumerated() {
      guard let ring = ValueParsing.ring(positions) else {
        invalid("geometry.coordinates", value: "ring \(index) of \(positions.count) positions")
        return nil
      }
      rings.append(ring)
    }
    guard let outerRing = rings.first else {
      invalid("geometry.coordinates", value: "no rings")
      return nil
    }
    return Polygon(outerRing: outerRing, holes: Array(rings.dropFirst()))
  }

  private func geometryType(_ type: String?, is expected: String, field: String) -> Bool {
    guard let type = required(type, field: field) else { return false }
    guard type == expected else {
      invalid(field, value: type)
      return false
    }
    return true
  }

  /**
   An elevation above mean sea level, in meters. Absent or invalid elevations are `nil`.

   - Parameters:
     - raw: The `elevation` object.
     - path: The path of the object holding `elevation`, or `nil` for the record itself.
   */
  func elevation(_ raw: RawElevation?, in path: String? = nil) -> Measurement<UnitLength>? {
    meters(raw, field: Self.field("elevation", in: path), datum: .meanSeaLevel)
  }

  /// A height above ground, in meters. Absent or invalid heights are `nil`.
  func height(_ raw: RawElevation?, field: String) -> Measurement<UnitLength>? {
    meters(raw, field: field, datum: .ground)
  }

  /// A value in meters (unit 0) above a reference datum. A missing datum is accepted.
  private func meters(
    _ raw: RawElevation?,
    field: String,
    datum: ReferenceDatum
  ) -> Measurement<UnitLength>? {
    guard let raw,
      let value = required(raw.value, field: "\(field).value"),
      let unit = required(raw.unit, field: "\(field).unit")
    else { return nil }
    guard UnitCode(rawValue: unit) == .meters else {
      invalid("\(field).unit", value: unit)
      return nil
    }
    if let referenceDatum = raw.referenceDatum, ReferenceDatum(rawValue: referenceDatum) != datum {
      invalid("\(field).referenceDatum", value: referenceDatum)
      return nil
    }
    return Measurement(value: value, unit: .meters)
  }

  /// The height of the geoid above the WGS-84 ellipsoid, from `elevationGeoid`.
  func geoidHeight(_ raw: RawElevationGeoid?) -> Measurement<UnitLength>? {
    guard let raw else { return nil }
    return required(raw.geoidHeight, field: "elevationGeoid.geoidHeight").map {
      Measurement(value: $0, unit: .meters)
    }
  }

  /// A vertical limit, or `nil` (with the problem reported) if its value, unit, or datum is
  /// missing or they don't combine. An absent limit is `nil` without a report.
  func verticalLimit(_ raw: RawVerticalLimit?, field: String) -> VerticalLimit? {
    guard let raw else { return nil }
    guard let value = required(raw.value, field: "\(field).value"),
      let unit = required(raw.unit, field: "\(field).unit"),
      let datum = required(raw.referenceDatum, field: "\(field).referenceDatum")
    else { return nil }
    guard let limit = ValueParsing.verticalLimit(value: value, unit: unit, referenceDatum: datum)
    else {
      invalid(
        field,
        value: "\(ValueParsing.describe(value)) unit \(unit) referenceDatum \(datum)"
      )
      return nil
    }
    return limit
  }

  /// A length in an OpenAIP length unit (0 meters, 1 feet, 2 nautical miles). An absent
  /// quantity is `nil` without a report.
  func length(_ raw: RawQuantity?, field: String) -> Measurement<UnitLength>? {
    guard let raw,
      let value = required(raw.value, field: "\(field).value"),
      let unit = required(raw.unit, field: "\(field).unit")
    else { return nil }
    return code(unit, field: "\(field).unit") { ValueParsing.length(value, unit: $0) }
  }

  /// A frequency (unit 1 kHz or 2 MHz). An absent frequency is `nil` without a report.
  func frequency(_ raw: RawFrequency?, field: String) -> Measurement<UnitFrequency>? {
    guard let raw else { return nil }
    return frequency(value: raw.value, unit: raw.unit, field: field)
  }

  /// A frequency written as a decimal string, such as `122.155`, with its unit code (1 kHz
  /// or 2 MHz). Reports a missing value or unit.
  func frequency(value: String?, unit: Int?, field: String) -> Measurement<UnitFrequency>? {
    guard let value = required(value, field: "\(field).value"),
      let unit = required(unit, field: "\(field).unit")
    else { return nil }
    guard let frequency = ValueParsing.frequency(value, unit: unit) else {
      invalid(field, value: "\(value) unit \(unit)")
      return nil
    }
    return frequency
  }

  /// A DME channel, such as `85X`. An absent channel is `nil` without a report.
  func channel(_ text: String?, field: String) -> DMEChannel? {
    code(text, field: field, parse: ValueParsing.channel)
  }

  /// The record's countries. A missing `country` is reported, and invalid codes are
  /// reported and omitted.
  func countries(_ raw: RawCountries?) -> [Locale.Region] {
    guard let raw = required(raw, field: "country") else { return [] }
    return raw.codes.compactMap { code($0, field: "country", parse: ValueParsing.region) }
  }

  /// The attached images. Images without a filename are reported and omitted.
  func images(_ raw: [RawImage]?) -> [Image] {
    (raw ?? []).compactMap { image in
      required(image.filename, field: "images.filename").map {
        Image(filename: $0, description: image.description)
      }
    }
  }

  /**
   Operating hours. An absent value is `nil` without a report, as is an absent or empty
   schedule, and the hours as a whole are `nil` when they hold neither a schedule nor remarks.
   Days that are missing or invalid are reported and omitted.

   The Core API's single-record responses give an empty list and the other responses none, so
   both mean the same.

   - Parameters:
     - raw: The record's hours object.
     - field: The object's field name, such as `hoursOfOperation`.
   */
  func operatingHours(_ raw: RawOperatingHours?, field: String) -> OperatingHours? {
    let days = raw?.operatingHours.flatMap { $0.isEmpty ? nil : $0 }
    guard let raw, days != nil || raw.remarks != nil else { return nil }
    let schedule = days.map { $0.compactMap { dailyHours($0, field: "\(field).operatingHours") } }
    return OperatingHours(schedule: schedule, remarks: raw.remarks)
  }

  private func dailyHours(_ raw: RawDailyHours, field: String) -> DailyHours? {
    guard let dayCode = required(raw.dayOfWeek, field: "\(field).dayOfWeek"),
      let day: Weekday = code(dayCode, field: "\(field).dayOfWeek")
    else { return nil }
    let start = code(raw.startTime, field: "\(field).startTime", parse: ValueParsing.timeOfDay),
      end = code(raw.endTime, field: "\(field).endTime", parse: ValueParsing.timeOfDay)
    guard (raw.startTime == nil) == (start == nil), (raw.endTime == nil) == (end == nil) else {
      return nil
    }
    let flags = (
      sunrise: raw.sunrise ?? false,
      sunset: raw.sunset ?? false,
      byNOTAM: raw.byNotam ?? false
    )
    guard
      let period = ValueParsing.period(
        sunrise: flags.sunrise,
        sunset: flags.sunset,
        byNOTAM: flags.byNOTAM,
        start: start,
        end: end
      )
    else {
      let times = [raw.startTime, raw.endTime].map { $0 ?? "none" }
      invalid(
        field,
        value: "sunrise \(flags.sunrise) sunset \(flags.sunset) byNotam \(flags.byNOTAM) "
          + "startTime \(times[0]) endTime \(times[1])"
      )
      return nil
    }
    return DailyHours(
      day: day,
      period: period,
      publicHolidaysExcluded: raw.publicHolidaysExcluded ?? false,
      remarks: raw.remarks
    )
  }
}
