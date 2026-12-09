import Foundation

extension SpecialRulesArea: RecordParsing {

  static func build(_ raw: Raw, context: RecordContext) -> Self? {
    guard let name = context.required(raw.name, field: "name"),
      let boundary = context.polygon(raw.geometry)
    else { return nil }
    return Self(
      id: context.id,
      name: name,
      type: context.required(raw.type, field: "type").flatMap { context.code($0, field: "type") },
      boundary: boundary,
      countries: context.countries(raw.country),
      activeFrom: raw.activeFrom,
      remarks: raw.remarks,
      createdAt: raw.createdAt,
      updatedAt: raw.updatedAt
    )
  }

  struct Raw: Decodable {
    let name: String?
    let type: Int?
    let geometry: RawPolygonGeometry?
    let country: RawCountries?
    let activeFrom: Date?
    let remarks: String?
    let createdAt: Date?
    let updatedAt: Date?
  }
}
