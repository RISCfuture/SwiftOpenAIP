import Foundation

extension ReportingPoint: RecordParsing {

  static func build(_ raw: Raw, context: RecordContext) -> Self? {
    guard let name = context.required(raw.name, field: "name"),
      let location = context.location(raw.geometry, elevation: raw.elevation)
    else { return nil }
    return Self(
      id: context.id,
      name: name,
      isCompulsory: raw.compulsory,
      countries: context.countries(raw.country),
      location: location,
      geoidHeight: context.geoidHeight(raw.elevationGeoid),
      airportIDs: raw.airports ?? [],
      remarks: raw.remarks,
      createdAt: raw.createdAt,
      updatedAt: raw.updatedAt
    )
  }

  struct Raw: Decodable {
    let name: String?
    let compulsory: Bool?
    let country: RawCountries?
    let geometry: RawPointGeometry?
    let elevation: RawElevation?
    let elevationGeoid: RawElevationGeoid?
    let airports: [String]?
    let remarks: String?
    let createdAt: Date?
    let updatedAt: Date?
  }
}
