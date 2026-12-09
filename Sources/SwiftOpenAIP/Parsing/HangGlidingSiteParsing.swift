import Foundation

extension HangGlidingSite: RecordParsing {

  static func build(_ raw: Raw, context: RecordContext) -> Self? {
    guard let name = context.required(raw.name, field: "name"),
      let location = context.location(raw.geometry, elevation: raw.elevation)
    else { return nil }
    return Self(
      id: context.id,
      name: name,
      type: context.code(raw.type, field: "type"),
      categories: context.codeSet(raw.category, field: "category"),
      access: context.codeSet(raw.access, field: "access"),
      isCertified: raw.certified,
      suitableWindDirections: context.codeSet(
        raw.suitableWindDirection,
        field: "suitableWindDirection"
      ),
      countries: context.countries(raw.country),
      location: location,
      geoidHeight: context.geoidHeight(raw.elevationGeoid),
      images: context.images(raw.images),
      remarks: raw.remarks,
      createdAt: raw.createdAt,
      updatedAt: raw.updatedAt
    )
  }

  struct Raw: Decodable {
    let name: String?
    let type: Int?
    let category: [Int]?
    let access: [Int]?
    let certified: Bool?
    let suitableWindDirection: [Int]?
    let country: RawCountries?
    let geometry: RawPointGeometry?
    let elevation: RawElevation?
    let elevationGeoid: RawElevationGeoid?
    let images: [RawImage]?
    let remarks: String?
    let createdAt: Date?
    let updatedAt: Date?
  }
}
