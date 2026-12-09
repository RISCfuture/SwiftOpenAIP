import Foundation

extension Navaid: RecordParsing {

  static func build(_ raw: Raw, context: RecordContext) -> Self? {
    guard let name = context.required(raw.name, field: "name"),
      let location = context.location(raw.geometry, elevation: raw.elevation)
    else { return nil }
    return Self(
      id: context.id,
      name: name,
      type: context.code(raw.type, field: "type"),
      identifier: context.code(
        raw.identifier,
        field: "identifier",
        parse: ValueParsing.navaidIdentifier
      ),
      countries: context.countries(raw.country),
      location: location,
      geoidHeight: context.geoidHeight(raw.elevationGeoid),
      magneticDeclination: raw.magneticDeclination.map { Measurement(value: $0, unit: .degrees) },
      isAlignedTrueNorth: raw.alignedTrueNorth,
      channel: context.channel(raw.channel, field: "channel"),
      frequency: context.frequency(raw.frequency, field: "frequency"),
      range: context.length(raw.range, field: "range"),
      hours: context.operatingHours(raw.hoursOfOperation, field: "hoursOfOperation"),
      images: context.images(raw.images),
      remarks: raw.remarks,
      createdAt: raw.createdAt,
      updatedAt: raw.updatedAt
    )
  }

  struct Raw: Decodable {
    let name: String?
    let type: Int?
    let identifier: String?
    let country: RawCountries?
    let geometry: RawPointGeometry?
    let elevation: RawElevation?
    let elevationGeoid: RawElevationGeoid?
    let magneticDeclination: Double?
    let alignedTrueNorth: Bool?
    let channel: String?
    let frequency: RawFrequency?
    let range: RawQuantity?
    let hoursOfOperation: RawOperatingHours?
    let images: [RawImage]?
    let remarks: String?
    let createdAt: Date?
    let updatedAt: Date?
  }
}
