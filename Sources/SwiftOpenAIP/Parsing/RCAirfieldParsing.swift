import Foundation

extension RCAirfield: RecordParsing {

  static func build(_ raw: Raw, context: RecordContext) -> Self? {
    guard let name = context.required(raw.name, field: "name"),
      let location = context.location(raw.geometry, elevation: raw.elevation)
    else { return nil }
    return Self(
      id: context.id,
      name: name,
      location: location,
      geoidHeight: context.geoidHeight(raw.elevationGeoid),
      countries: context.countries(raw.country),
      operatorName: raw.operator,
      allowsElectric: raw.electric ?? false,
      allowsCombustion: raw.combustion ?? false,
      allowsTurbine: raw.turbine ?? false,
      permittedAltitude: context.verticalLimit(raw.permittedAltitude, field: "permittedAltitude"),
      hours: context.operatingHours(raw.hoursOfOperation, field: "hoursOfOperation"),
      website: raw.website,
      remarks: raw.remarks,
      images: context.images(raw.images),
      OSMID: context.code(raw.osmId, field: "osmId", parse: UInt64.init),
      OSMTags: raw.osmTags?.values ?? [:],
      OSMUpdatedAt: raw.osmUpdatedAt,
      createdAt: raw.createdAt,
      updatedAt: raw.updatedAt
    )
  }

  struct Raw: Decodable {
    let name: String?
    let `operator`: String?
    let country: RawCountries?
    let geometry: RawPointGeometry?
    let elevation: RawElevation?
    let elevationGeoid: RawElevationGeoid?
    let electric: Bool?
    let combustion: Bool?
    let turbine: Bool?
    let permittedAltitude: RawVerticalLimit?
    let hoursOfOperation: RawOperatingHours?
    let website: String?
    let remarks: String?
    let images: [RawImage]?
    let osmId: String?
    let osmTags: RawOSMTags?
    let osmUpdatedAt: Date?
    let createdAt: Date?
    let updatedAt: Date?
  }
}
