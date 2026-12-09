import Foundation

extension Obstacle: RecordParsing {

  static func build(_ raw: Raw, context: RecordContext) -> Self? {
    guard let name = context.required(raw.name, field: "name"),
      let location = context.location(raw.geometry, elevation: raw.elevation)
    else { return nil }
    let (ellipsoidHeight, geoidHeight) = ellipsoidAndGeoidHeights(raw.elevationGeoid, context)
    return Self(
      id: context.id,
      name: name,
      type: context.code(raw.type, field: "type"),
      countries: context.countries(raw.country),
      location: location,
      ellipsoidHeight: ellipsoidHeight,
      geoidHeight: geoidHeight,
      height: context.height(raw.height, field: "height"),
      OSMID: context.code(raw.osmId, field: "osmId", parse: UInt64.init),
      OSMTags: raw.osmTags?.values ?? [:],
      OSMUpdatedAt: raw.osmUpdatedAt,
      createdAt: raw.createdAt,
      updatedAt: raw.updatedAt
    )
  }

  private static func ellipsoidAndGeoidHeights(
    _ raw: RawElevationGeoid?,
    _ context: RecordContext
  ) -> (ellipsoid: Measurement<UnitLength>?, geoid: Measurement<UnitLength>?) {
    guard let raw else { return (nil, nil) }
    let ellipsoid = context.required(raw.hae, field: "elevationGeoid.hae")
    return (ellipsoid.map { Measurement(value: $0, unit: .meters) }, context.geoidHeight(raw))
  }

  struct Raw: Decodable {
    let name: String?
    let type: Int?
    let country: RawCountries?
    let geometry: RawPointGeometry?
    let elevation: RawElevation?
    let elevationGeoid: RawElevationGeoid?
    let height: RawElevation?
    let osmId: String?
    let osmTags: RawOSMTags?
    let osmUpdatedAt: Date?
    let createdAt: Date?
    let updatedAt: Date?
  }
}
