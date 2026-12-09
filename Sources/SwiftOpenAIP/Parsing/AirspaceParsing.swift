import Foundation

extension Airspace: RecordParsing {
  private static let squawkLength = 4
  private static let octalDigits = UInt8(ascii: "0")...UInt8(ascii: "7")

  static func build(_ raw: Raw, context: RecordContext) -> Self? {
    guard let name = context.required(raw.name, field: "name"),
      let boundary = context.polygon(raw.geometry)
    else { return nil }
    return Self(
      id: context.id,
      name: name,
      type: context.required(raw.type, field: "type").flatMap { context.code($0, field: "type") },
      ICAOClass: context.required(raw.icaoClass, field: "icaoClass").flatMap {
        context.code($0, field: "icaoClass")
      },
      activity: context.code(raw.activity, field: "activity"),
      activatedOnDemand: raw.onDemand ?? false,
      activatedOnRequest: raw.onRequest ?? false,
      activatedByNOTAM: raw.byNotam ?? false,
      requiresSpecialAgreement: raw.specialAgreement ?? false,
      complianceRequested: raw.requestCompliance ?? false,
      boundary: boundary,
      countries: context.countries(raw.country),
      upperLimit: requiredLimit(raw.upperLimit, field: "upperLimit", context: context),
      lowerLimit: requiredLimit(raw.lowerLimit, field: "lowerLimit", context: context),
      upperLimitMaximum: context.verticalLimit(raw.upperLimitMax, field: "upperLimitMax"),
      lowerLimitMinimum: context.verticalLimit(raw.lowerLimitMin, field: "lowerLimitMin"),
      frequencies: (raw.frequencies ?? []).compactMap { frequency($0, context: context) },
      transponderSettings: (raw.transponderSettings ?? []).compactMap {
        transponderSetting($0, context: context)
      },
      hours: context.operatingHours(raw.hoursOfOperation, field: "hoursOfOperation"),
      activeFrom: raw.activeFrom,
      activeUntil: raw.activeUntil,
      remarks: raw.remarks,
      createdAt: raw.createdAt,
      updatedAt: raw.updatedAt
    )
  }

  private static func requiredLimit(
    _ raw: RawVerticalLimit?,
    field: String,
    context: RecordContext
  ) -> VerticalLimit? {
    context.required(raw, field: field).flatMap { context.verticalLimit($0, field: field) }
  }

  private static func frequency(_ raw: RawAirspaceFrequency, context: RecordContext) -> Frequency? {
    let field = "frequencies"
    if let unit = raw.unit, FrequencyUnitCode(rawValue: unit) != .megahertz {
      context.invalid("\(field).unit", value: unit)
      return nil
    }
    return context.frequency(value: raw.value, unit: raw.unit, field: field).map {
      Frequency(value: $0, name: raw.name, isPrimary: raw.primary ?? false, remarks: raw.remarks)
    }
  }

  private static func transponderSetting(
    _ raw: RawTransponderSetting,
    context: RecordContext
  ) -> TransponderSetting? {
    guard let code = context.required(raw.code, field: "transponderSettings.code"),
      let isPrimary = context.required(raw.primary, field: "transponderSettings.primary")
    else { return nil }
    guard isSquawk(code) else {
      context.invalid("transponderSettings.code", value: code)
      return nil
    }
    return TransponderSetting(code: code, isPrimary: isPrimary, remarks: raw.remarks)
  }

  private static func isSquawk(_ code: String) -> Bool {
    code.utf8.count == squawkLength && code.utf8.allSatisfy(octalDigits.contains)
  }

  struct Raw: Decodable {
    let name: String?
    let type: Int?
    let icaoClass: Int?
    let activity: Int?
    let onDemand: Bool?
    let onRequest: Bool?
    let byNotam: Bool?
    let specialAgreement: Bool?
    let requestCompliance: Bool?
    let geometry: RawPolygonGeometry?
    let country: RawCountries?
    let upperLimit: RawVerticalLimit?
    let lowerLimit: RawVerticalLimit?
    let upperLimitMax: RawVerticalLimit?
    let lowerLimitMin: RawVerticalLimit?
    let frequencies: [RawAirspaceFrequency]?
    let transponderSettings: [RawTransponderSetting]?
    let hoursOfOperation: RawOperatingHours?
    let activeFrom: Date?
    let activeUntil: Date?
    let remarks: String?
    let createdAt: Date?
    let updatedAt: Date?
  }

  /// One entry of `frequencies`: `{value: "123.625", unit: 2 (MHz), name, primary, remarks}`.
  struct RawAirspaceFrequency: Decodable {
    let value: String?
    let unit: Int?
    let name: String?
    let primary: Bool?
    let remarks: String?
  }

  /// One entry of `transponderSettings`: `{code: "7000", primary, remarks}`.
  struct RawTransponderSetting: Decodable {
    let code: String?
    let primary: Bool?
    let remarks: String?
  }
}
