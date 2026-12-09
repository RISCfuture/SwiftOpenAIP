import Foundation

extension Airport: RecordParsing {

  static func build(_ raw: Raw, context: RecordContext) -> Self? {
    guard let name = context.required(raw.name, field: "name"),
      let location = context.location(raw.geometry, elevation: raw.elevation)
    else { return nil }
    return Self(
      id: context.id,
      name: name,
      ICAOCode: context.code(raw.icaoCode, field: "icaoCode", parse: ICAOCode),
      IATACode: context.code(raw.iataCode, field: "iataCode", parse: IATACode),
      alternateIdentifier: raw.altIdentifier,
      type: context.code(raw.type, field: "type"),
      countries: context.countries(raw.country),
      location: location,
      geoidHeight: context.geoidHeight(raw.elevationGeoid),
      trafficTypes: context.codeSet(raw.trafficType, field: "trafficType"),
      magneticDeclination: raw.magneticDeclination.map { Measurement(value: $0, unit: .degrees) },
      requiresPPR: raw.ppr ?? false,
      isPrivate: raw.private ?? false,
      hasSkydiveActivity: raw.skydiveActivity ?? false,
      isWinchOnly: raw.winchOnly ?? false,
      services: services(raw.services, context: context),
      frequencies: (raw.frequencies ?? []).compactMap { frequency($0, context: context) },
      runways: (raw.runways ?? []).compactMap { Runway.build($0, context: context) },
      hours: context.operatingHours(raw.hoursOfOperation, field: "hoursOfOperation"),
      contact: raw.contact,
      telephoneServices: (raw.telephoneServices ?? []).compactMap {
        telephoneService($0, context: context)
      },
      images: context.images(raw.images),
      remarks: raw.remarks,
      createdAt: raw.createdAt,
      updatedAt: raw.updatedAt
    )
  }

  private static func ICAOCode(_ text: String) -> String? {
    text.wholeMatch(of: /[A-Z]{4}/) == nil ? nil : text
  }

  private static func IATACode(_ text: String) -> String? {
    text.wholeMatch(of: /[A-Z]{3}/) == nil ? nil : text
  }

  private static func services(_ raw: Raw.Services?, context: RecordContext) -> Services {
    Services(
      fuelTypes: context.codeSet(raw?.fuelTypes, field: "services.fuelTypes"),
      chargingStations: context.codeSet(raw?.chargingStations, field: "services.chargingStations"),
      gliderTowing: context.codeSet(raw?.gliderTowing, field: "services.gliderTowing"),
      handlingFacilities: context.codeSet(
        raw?.handlingFacilities,
        field: "services.handlingFacilities"
      ),
      passengerFacilities: context.codeSet(
        raw?.passengerFacilities,
        field: "services.passengerFacilities"
      )
    )
  }

  private static func frequency(_ raw: Raw.Frequency, context: RecordContext) -> Frequency? {
    guard
      let frequency = context.frequency(value: raw.value, unit: raw.unit, field: "frequencies"),
      let typeCode = context.required(raw.type, field: "frequencies.type"),
      let isPrimary = context.required(raw.primary, field: "frequencies.primary"),
      let isPublicUse = context.required(raw.publicUse, field: "frequencies.publicUse")
    else { return nil }
    return Frequency(
      frequency: frequency,
      type: context.code(typeCode, field: "frequencies.type"),
      name: raw.name,
      isPrimary: isPrimary,
      isPublicUse: isPublicUse,
      remarks: raw.remarks
    )
  }

  private static func telephoneService(
    _ raw: Raw.TelephoneService,
    context: RecordContext
  ) -> TelephoneService? {
    guard let name = context.required(raw.name, field: "telephoneServices.name"),
      let phoneNumber = context.required(raw.phoneNumber, field: "telephoneServices.phoneNumber")
    else { return nil }
    return TelephoneService(name: name, phoneNumber: phoneNumber, remarks: raw.remarks)
  }

  struct Raw: Decodable {
    let name: String?
    let icaoCode: String?
    let iataCode: String?
    let altIdentifier: String?
    let type: Int?
    let country: RawCountries?
    let geometry: RawPointGeometry?
    let elevation: RawElevation?
    let elevationGeoid: RawElevationGeoid?
    let trafficType: [Int]?
    let magneticDeclination: Double?
    let ppr: Bool?
    let `private`: Bool?
    let skydiveActivity: Bool?
    let winchOnly: Bool?
    let services: Services?
    let frequencies: [Frequency]?
    let runways: [Runway]?
    let hoursOfOperation: RawOperatingHours?
    let contact: String?
    let telephoneServices: [TelephoneService]?
    let images: [RawImage]?
    let remarks: String?
    let createdAt: Date?
    let updatedAt: Date?

    struct Services: Decodable {
      let fuelTypes: [Int]?
      let chargingStations: [Int]?
      let gliderTowing: [Int]?
      let handlingFacilities: [Int]?
      let passengerFacilities: [Int]?
    }

    struct Frequency: Decodable {
      let value: String?
      let unit: Int?
      let type: Int?
      let name: String?
      let primary: Bool?
      let publicUse: Bool?
      let remarks: String?
    }

    struct TelephoneService: Decodable {
      let name: String?
      let phoneNumber: String?
      let remarks: String?
    }

    struct Runway: Decodable {
      let designator: String?
      let trueHeading: Double?
      let alignedTrueNorth: Bool?
      let operations: Int?
      let mainRunway: Bool?
      let turnDirection: Int?
      let landingOnly: Bool?
      let takeOffOnly: Bool?
      let surface: Surface?
      let dimension: Dimension?
      let declaredDistance: DeclaredDistance?
      let thresholdLocation: Threshold?
      let exclusiveAircraftType: [Int]?
      let pilotCtrlLighting: Bool?
      let lightingSystem: [Int]?
      let visualApproachAids: [Int]?
      let instrumentApproachAids: [ApproachAid]?
      let remarks: String?
    }

    struct Surface: Decodable {
      let composition: [Int]?
      let mainComposite: Int?
      let condition: Int?
      let mtow: RawQuantity?
      let pcn: String?
      let remarks: String?
    }

    struct Dimension: Decodable {
      let length: RawQuantity?
      let width: RawQuantity?
    }

    struct DeclaredDistance: Decodable {
      let tora: RawQuantity?
      let toda: RawQuantity?
      let asda: RawQuantity?
      let lda: RawQuantity?
    }

    struct Threshold: Decodable {
      let geometry: RawPointGeometry?
      let elevation: RawElevation?
    }

    struct ApproachAid: Decodable {
      let identifier: String?
      let frequency: RawFrequency?
      let channel: String?
      let alignedTrueNorth: Bool?
      let type: Int?
      let hoursOfOperation: RawOperatingHours?
      let remarks: String?
    }
  }
}

extension Runway {
  private static let path = "runways"
  private static let headings = 0.0...360.0

  static func build(_ raw: Airport.Raw.Runway, context: RecordContext) -> Self? {
    guard
      let designator = context.required(raw.designator, field: "\(path).designator").flatMap({
        context.code($0, field: "\(path).designator", parse: designator)
      }),
      let trueHeading = context.required(raw.trueHeading, field: "\(path).trueHeading").flatMap({
        context.code($0, field: "\(path).trueHeading", parse: trueHeading)
      }),
      let isAlignedTrueNorth = context.required(
        raw.alignedTrueNorth,
        field: "\(path).alignedTrueNorth"
      ),
      let isMain = context.required(raw.mainRunway, field: "\(path).mainRunway"),
      let surface = context.required(raw.surface, field: "\(path).surface").flatMap({
        Surface.build($0, context: context)
      })
    else { return nil }
    let dimension = context.required(raw.dimension, field: "\(path).dimension")
    return Self(
      designator: designator,
      trueHeading: trueHeading,
      isAlignedTrueNorth: isAlignedTrueNorth,
      operations: context.required(raw.operations, field: "\(path).operations").flatMap {
        context.code($0, field: "\(path).operations")
      },
      isMain: isMain,
      turnDirection: context.code(raw.turnDirection, field: "\(path).turnDirection"),
      isLandingOnly: raw.landingOnly ?? false,
      isTakeoffOnly: raw.takeOffOnly ?? false,
      surface: surface,
      length: distance(dimension?.length, field: "\(path).dimension.length", context: context),
      width: distance(dimension?.width, field: "\(path).dimension.width", context: context),
      declaredDistances: declaredDistances(
        context.required(raw.declaredDistance, field: "\(path).declaredDistance"),
        context: context
      ),
      threshold: threshold(raw.thresholdLocation, context: context),
      exclusiveAircraftTypes: context.codeSet(
        raw.exclusiveAircraftType,
        field: "\(path).exclusiveAircraftType"
      ),
      hasPilotControlledLighting: raw.pilotCtrlLighting ?? false,
      lightingSystems: context.codeSet(raw.lightingSystem, field: "\(path).lightingSystem"),
      visualApproachAids: context.codeSet(
        raw.visualApproachAids,
        field: "\(path).visualApproachAids"
      ),
      instrumentApproachAids: (raw.instrumentApproachAids ?? []).compactMap {
        InstrumentApproachAid.build($0, context: context)
      },
      remarks: raw.remarks
    )
  }

  private static func designator(_ text: String) -> String? {
    text.wholeMatch(of: /(0[1-9]|[12]\d|3[0-6])[LCR]?/) == nil ? nil : text
  }

  private static func trueHeading(_ degrees: Double) -> Measurement<UnitAngle>? {
    headings.contains(degrees) ? Measurement(value: degrees, unit: .degrees) : nil
  }

  /// A runway distance in meters. OpenAIP writes a distance it doesn't know as zero, which is
  /// `nil`.
  private static func distance(
    _ raw: RawQuantity?,
    field: String,
    context: RecordContext
  ) -> Measurement<UnitLength>? {
    guard let raw, raw.value != 0 else { return nil }
    if let value = raw.value, value < 0 {
      context.invalid("\(field).value", value: ValueParsing.describe(value))
      return nil
    }
    return context.length(raw, field: field)
  }

  private static func declaredDistances(
    _ raw: Airport.Raw.DeclaredDistance?,
    context: RecordContext
  ) -> DeclaredDistances {
    let field = "\(path).declaredDistance"
    return DeclaredDistances(
      TORA: distance(raw?.tora, field: "\(field).tora", context: context),
      TODA: distance(raw?.toda, field: "\(field).toda", context: context),
      ASDA: distance(raw?.asda, field: "\(field).asda", context: context),
      LDA: distance(raw?.lda, field: "\(field).lda", context: context)
    )
  }

  private static func threshold(_ raw: Airport.Raw.Threshold?, context: RecordContext)
    -> Location?
  {
    guard let raw else { return nil }
    let field = "\(path).thresholdLocation"
    _ = context.required(raw.elevation, field: "\(field).elevation")
    return context.location(raw.geometry, elevation: raw.elevation, in: field)
  }
}

extension Runway.Surface {
  private static let path = "runways.surface"

  static func build(_ raw: Airport.Raw.Surface, context: RecordContext) -> Self? {
    guard
      let compositionCodes = context.required(raw.composition, field: "\(path).composition"),
      let mainCompositeCode = context.required(raw.mainComposite, field: "\(path).mainComposite"),
      let conditionCode = context.required(raw.condition, field: "\(path).condition")
    else { return nil }
    return Self(
      composition: context.codeSet(compositionCodes, field: "\(path).composition"),
      mainComposite: context.code(mainCompositeCode, field: "\(path).mainComposite"),
      condition: context.code(conditionCode, field: "\(path).condition"),
      MTOW: MTOW(raw.mtow, context: context),
      PCN: context.code(raw.pcn, field: "\(path).pcn", parse: Runway.PCN.init(text:)),
      remarks: raw.remarks
    )
  }

  /// A maximum takeoff mass, which OpenAIP writes in metric tons (unit 9).
  private static func MTOW(_ raw: RawQuantity?, context: RecordContext) -> Measurement<UnitMass>? {
    let field = "\(path).mtow"
    guard let raw,
      let value = context.required(raw.value, field: "\(field).value"),
      let unit = context.required(raw.unit, field: "\(field).unit")
    else { return nil }
    guard UnitCode(rawValue: unit) == .metricTons else {
      context.invalid("\(field).unit", value: unit)
      return nil
    }
    guard value > 0 else {
      context.invalid("\(field).value", value: ValueParsing.describe(value))
      return nil
    }
    return Measurement(value: value, unit: .metricTons)
  }
}

extension Runway.PCN {
  private static let numbers: ClosedRange<UInt8> = 1...200

  /// Reads a PCN written `number/pavement/subgrade/tire pressure/evaluation`, such as
  /// `40/F/A/W/T`, in either case.
  init?(text: String) {
    guard let match = text.uppercased().wholeMatch(of: /(\d{1,3})\/(.)\/(.)\/(.)\/(.)/),
      let number = UInt8(match.1), Self.numbers.contains(number),
      let pavementType = PavementType(rawValue: String(match.2)),
      let subgradeStrength = SubgradeStrength(rawValue: String(match.3)),
      let tirePressure = TirePressure(rawValue: String(match.4)),
      let evaluation = Evaluation(rawValue: String(match.5))
    else { return nil }
    self.init(
      number: number,
      pavementType: pavementType,
      subgradeStrength: subgradeStrength,
      tirePressure: tirePressure,
      evaluation: evaluation
    )
  }
}

extension Runway.InstrumentApproachAid {
  private static let path = "runways.instrumentApproachAids"

  static func build(_ raw: Airport.Raw.ApproachAid, context: RecordContext) -> Self? {
    guard
      let frequency = context.required(raw.frequency, field: "\(path).frequency").flatMap({
        context.frequency($0, field: "\(path).frequency")
      }),
      let typeCode = context.required(raw.type, field: "\(path).type"),
      let isAlignedTrueNorth = context.required(
        raw.alignedTrueNorth,
        field: "\(path).alignedTrueNorth"
      )
    else { return nil }
    return Self(
      identifier: context.code(
        raw.identifier,
        field: "\(path).identifier",
        parse: ValueParsing.navaidIdentifier
      ),
      frequency: frequency,
      channel: context.channel(raw.channel, field: "\(path).channel"),
      isAlignedTrueNorth: isAlignedTrueNorth,
      type: context.code(typeCode, field: "\(path).type"),
      hours: context.operatingHours(raw.hoursOfOperation, field: "\(path).hoursOfOperation"),
      remarks: raw.remarks
    )
  }
}
