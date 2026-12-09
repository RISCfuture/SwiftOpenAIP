import Foundation

/*
 Decodable mirrors of the JSON objects several layers share. Every field is optional and
 codes stay integers, so a missing or unknown value is reported by the record's builder
 rather than failing the decoding of the whole record.
 */

/// A GeoJSON `Point` geometry: `{type: "Point", coordinates: [lon, lat]}`.
struct RawPointGeometry: Decodable {
  let type: String?
  let coordinates: [Double]?
}

/// A GeoJSON `Polygon` geometry: `{type: "Polygon", coordinates: [[[lon, lat], …], …]}`.
struct RawPolygonGeometry: Decodable {
  let type: String?
  let coordinates: [[[Double]]]?
}

/// An elevation or height: `{value, unit: 0 (meters), referenceDatum: 0 (ground) or 1 (MSL)}`.
struct RawElevation: Decodable {
  let value: Double?
  let unit: Int?
  let referenceDatum: Int?
}

/// The geoid at a point: `{hae, geoidHeight}`, both in meters.
struct RawElevationGeoid: Decodable {
  let hae: Double?
  let geoidHeight: Double?
}

/**
 A vertical limit: `{value, unit, referenceDatum}`, with units 0 meters, 1 feet, or 6 flight
 level, and reference datums 0 ground, 1 MSL, or 2 standard pressure.
 */
struct RawVerticalLimit: Decodable {
  let value: Double?
  let unit: Int?
  let referenceDatum: Int?
}

/// A value with a unit code: `{value, unit}`, such as a runway length or a navaid range.
struct RawQuantity: Decodable {
  let value: Double?
  let unit: Int?
}

/// A frequency: `{value: "122.155", unit: 1 (kHz) or 2 (MHz)}`.
struct RawFrequency: Decodable {
  let value: String?
  let unit: Int?
}

/// Operating hours: `{operatingHours: [...], remarks}`.
struct RawOperatingHours: Decodable {
  let operatingHours: [RawDailyHours]?
  let remarks: String?
}

/// One entry of `operatingHours`.
struct RawDailyHours: Decodable {
  let dayOfWeek: Int?
  let startTime: String?
  let endTime: String?
  let sunrise: Bool?
  let sunset: Bool?
  let byNotam: Bool?
  let publicHolidaysExcluded: Bool?
  let remarks: String?
}

/// An image attached to a record: `{filename, description}`.
struct RawImage: Decodable {
  let filename: String?
  let description: String?
}

/// A record's `country`: a single ISO code, or an array of them.
struct RawCountries: Decodable {
  let codes: [String]

  init(from decoder: any Decoder) throws {
    let container = try decoder.singleValueContainer()
    if let code = try? container.decode(String.self) {
      codes = [code]
    } else {
      codes = try container.decode([String].self)
    }
  }
}

/// OpenStreetMap tags. A value that is an object of strings is kept as its compact JSON text.
struct RawOSMTags: Decodable {
  let values: [String: String]

  init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: AnyKey.self)
    values = try Dictionary(
      uniqueKeysWithValues: container.allKeys.map {
        ($0.stringValue, try Self.text(in: container, forKey: $0))
      }
    )
  }

  private static func text(
    in container: KeyedDecodingContainer<AnyKey>,
    forKey key: AnyKey
  ) throws -> String {
    if let string = try? container.decode(String.self, forKey: key) { return string }
    let object = try container.decode([String: String].self, forKey: key)
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
    let data = try encoder.encode(object)
    guard let text = String(data: data, encoding: .utf8) else {
      throw DecodingError.dataCorruptedError(
        forKey: key,
        in: container,
        debugDescription: "Unreadable tag value"
      )
    }
    return text
  }

  private struct AnyKey: CodingKey {
    let stringValue: String
    var intValue: Int? { nil }

    init?(stringValue: String) { self.stringValue = stringValue }

    init?(intValue _: Int) { nil }
  }
}
