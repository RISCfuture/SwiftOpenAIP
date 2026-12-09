import Foundation

extension Hotspot: RecordParsing {

  static func build(_ raw: Raw, context: RecordContext) -> Self? {
    guard let name = context.required(raw.name, field: "name"),
      let location = context.location(raw.geometry, elevation: raw.elevation)
    else { return nil }
    return Self(
      id: context.id,
      name: name,
      type: context.code(raw.type, field: "type"),
      reliability: context.code(raw.reliability, field: "reliability"),
      occurrence: context.code(raw.occurrence, field: "occurrence"),
      categories: context.codeSet(raw.category, field: "category"),
      countries: context.countries(raw.country),
      location: location,
      geoidHeight: context.geoidHeight(raw.elevationGeoid),
      timesOfDay: context.codeSet(raw.timeOfDay, field: "timeOfDay"),
      favorableTimesOfDay: context.codeSet(raw.favTimeOfDay, field: "favTimeOfDay"),
      favorableWindDirections: context.codeSet(raw.favWindDirection, field: "favWindDirection"),
      requiredWindDirections: context.codeSet(raw.reqWindDirection, field: "reqWindDirection"),
      remarks: raw.remarks,
      createdAt: raw.createdAt,
      updatedAt: raw.updatedAt
    )
  }

  struct Raw: Decodable {
    let name: String?
    let type: Int?
    let reliability: Int?
    let occurrence: Int?
    let category: [Int]?
    let country: RawCountries?
    let geometry: RawPointGeometry?
    let elevation: RawElevation?
    let elevationGeoid: RawElevationGeoid?
    let timeOfDay: [Int]?
    let favTimeOfDay: [Int]?
    let favWindDirection: [Int]?
    let reqWindDirection: [Int]?
    let remarks: String?
    let createdAt: Date?
    let updatedAt: Date?
  }
}
