import Foundation
import Testing

@testable import SwiftOpenAIP

@Suite
struct `Airport records` {
  private static let fixture = "apt.json"

  private static let surface = #"{"composition": [0], "mainComposite": 0, "condition": 0}"#
  private static let dimension =
    #"{"length": {"value": 800, "unit": 0}, "width": {"value": 20, "unit": 0}}"#
  private static let declaredDistance =
    #"{"tora": {"value": 800, "unit": 0}, "lda": {"value": 750, "unit": 0}}"#
  private static let runway = runway()

  /// A runway record with the fields every runway has, plus `fields`.
  private static func runway(
    _ fields: String = "",
    designator: String? = "09",
    surface: String = surface,
    dimension: String = dimension,
    declaredDistance: String = declaredDistance
  ) -> String {
    let designatorField = designator.map { #""designator": "\#($0)", "# } ?? ""
    return """
      {\(designatorField)"trueHeading": 90, "alignedTrueNorth": false, "operations": 0,
       "mainRunway": true, "surface": \(surface), "dimension": \(dimension),
       "declaredDistance": \(declaredDistance)\(fields.isEmpty ? "" : ", ")\(fields)}
      """
  }

  /// An airport record with the fields every airport has, plus `fields`.
  private static func airport(
    _ fields: String = "",
    type: String = "2",
    trafficType: String = "[0]"
  ) -> String {
    """
    {"_id": "apt1", "name": "TEST", "type": \(type), "trafficType": \(trafficType),
     "country": "CH",
     "geometry": {"type": "Point", "coordinates": [8.5, 47.4]},
     "elevation": {"value": 400, "unit": 0, "referenceDatum": 1}\(fields.isEmpty ? "" : ", ")
     \(fields)}
    """
  }

  /// An airport record with the single runway `runway`.
  private static func airport(runway: String) -> String {
    airport(#""runways": [\#(runway)]"#)
  }

  private static func fixtureAirport(_ ICAOCode: String) throws -> Airport {
    let (records, _) = try Fixtures.records(Airport.self, fixture: fixture)
    return try #require(records.first { $0.ICAOCode == ICAOCode })
  }

  @Test
  func `reads every record in the fixture without problems`() throws {
    let (records, problems) = try Fixtures.records(Airport.self, fixture: Self.fixture)
    #expect(records.count == 15)
    #expect(problems.isEmpty, "\(problems)")
  }

  @Test
  func `reads an international airport's identity, services, and frequencies`() throws {
    let airport = try Self.fixtureAirport("EDDR")

    #expect(airport.id == "62614aa65e9ded57104454d7")
    #expect(airport.name == "SAARBRUECKEN")
    #expect(airport.type == .internationalAirport)
    #expect(airport.trafficTypes == [.VFR, .IFR])
    #expect(airport.countries == [Locale.Region("DE")])
    #expect(airport.location.latitudeDeg == 49.2144)
    #expect(airport.location.longitudeDeg == 7.1094)
    #expect(airport.location.elevation == Measurement(value: 322, unit: .meters))
    #expect(airport.geoidHeight == Measurement(value: 48, unit: .meters))
    #expect(airport.magneticDeclination == Measurement(value: 3, unit: .degrees))
    #expect(!airport.requiresPPR && !airport.isPrivate)
    #expect(airport.services.fuelTypes == [.AVGAS, .jetA1])
    #expect(airport.services.handlingFacilities == Set(Airport.HandlingFacility.allCases))
    #expect(
      airport.services.passengerFacilities == [
        .bankOffice, .customs, .medicalFacility, .restaurant, .sanitation, .transportation
      ]
    )
    #expect(airport.frequencies.count == 4)
    let primary = airport.frequencies.filter(\.isPrimary)
    let tower = try #require(primary.only)
    #expect(tower.type == .tower)
    #expect(tower.name == "SAARBRUECKEN TOWER")
    #expect(tower.frequency == Measurement(value: 118.355, unit: .megahertz))
    #expect(airport.createdAt == ValueParsing.date("2022-04-21T12:14:30.410Z"))
  }

  @Test
  func `reads a runway's surface, distances, threshold, and lighting`() throws {
    let runway = try #require(try Self.fixtureAirport("EDDR").runways.first)

    #expect(runway.designator == "08")
    #expect(runway.trueHeading == Measurement(value: 87, unit: .degrees))
    #expect(runway.operations == .active)
    #expect(runway.isMain)
    #expect(runway.turnDirection == .both)
    #expect(runway.surface.composition == [.asphalt])
    #expect(runway.surface.mainComposite == .asphalt)
    #expect(runway.surface.condition == .good)
    #expect(
      runway.surface.PCN
        == Runway.PCN(
          number: 58,
          pavementType: .flexible,
          subgradeStrength: .high,
          tirePressure: .high,
          evaluation: .technical
        )
    )
    #expect(runway.length == Measurement(value: 1990, unit: .meters))
    #expect(runway.width == Measurement(value: 45, unit: .meters))
    #expect(
      runway.declaredDistances
        == Runway.DeclaredDistances(
          TORA: Measurement(value: 1900, unit: .meters),
          TODA: Measurement(value: 2000, unit: .meters),
          ASDA: Measurement(value: 1900, unit: .meters),
          LDA: Measurement(value: 1840, unit: .meters)
        )
    )
    let threshold = try #require(runway.threshold)
    #expect(threshold.latitudeDeg == 49.21418232668296)
    #expect(threshold.elevation == Measurement(value: 312, unit: .meters))
    #expect(
      runway.lightingSystems == [
        .runwayEndIdentifier, .runwayEnd, .runwayEdge, .runwayCenterline, .approach, .threshold
      ]
    )
    #expect(runway.visualApproachAids == [.PAPI])
  }

  @Test
  func `reads a runway's instrument approach aids`() throws {
    let runway = try #require(try Self.fixtureAirport("EDDR").runways.last)
    let aids = runway.instrumentApproachAids

    #expect(aids.map(\.type) == [.ILS, .DME])
    #expect(aids.allSatisfy { $0.identifier == "DSB" })
    #expect(aids[0].frequency == Measurement(value: 111.1, unit: .megahertz))
    #expect(aids[0].remarks == "CAT 1")
    #expect(aids[0].hours?.schedule?.count == 7)
    #expect(aids[1].channel == DMEChannel(number: 48, band: .X))
  }

  @Test
  func `reads telephone services, contact details, and runway mass limits`() throws {
    let airport = try Self.fixtureAirport("KOJC")

    #expect(airport.IATACode == "OJC")
    #expect(airport.alternateIdentifier == "OJC")
    #expect(airport.contact?.hasPrefix("MANAGER\nBRYAN JOHNSON") == true)
    #expect(airport.services.fuelTypes == [.superPlus, .jetA])
    #expect(airport.hours?.schedule?.map(\.day) == Weekday.allCases)
    #expect(
      airport.telephoneServices == [
        .init(name: "COLUMBIA (toll-free)", phoneNumber: "1-800-WX-BRIEF"),
        .init(name: "ATIS", phoneNumber: "913-764-9272", remarks: "Hours: 24")
      ]
    )
    let runway = try #require(airport.runways.first)
    #expect(runway.surface.MTOW == Measurement(value: 28, unit: .metricTons))
    #expect(runway.hasPilotControlledLighting)
    #expect(runway.turnDirection == .left)
  }

  @Test
  func `reports unknown codes and keeps the record`() throws {
    let json = Self.airport(
      """
      "services": {"fuelTypes": [1, 42]},
      "frequencies": [{"value": "122.155", "unit": 2, "type": 99, "primary": true,
                       "publicUse": true}],
      "runways": [\(Self.runway(#""turnDirection": 9, "lightingSystem": [2, 10]"#))]
      """,
      type: "99",
      trafficType: "[0, 7]"
    )
    let (airport, problems) = try Fixtures.record(Airport.self, json: json)

    let record = try #require(airport)
    #expect(record.type == nil)
    #expect(record.trafficTypes == [.VFR])
    #expect(record.services.fuelTypes == [.AVGAS])
    #expect(record.frequencies.map(\.type) == [nil])
    #expect(record.runways.map(\.turnDirection) == [nil])
    #expect(record.runways.map(\.lightingSystems) == [[.runwayEdge]])
    #expect(
      problems == [
        .invalid(layer: .airports, id: "apt1", field: "type", value: "99"),
        .invalid(layer: .airports, id: "apt1", field: "trafficType", value: "7"),
        .invalid(layer: .airports, id: "apt1", field: "services.fuelTypes", value: "42"),
        .invalid(layer: .airports, id: "apt1", field: "frequencies.type", value: "99"),
        .invalid(layer: .airports, id: "apt1", field: "runways.turnDirection", value: "9"),
        .invalid(layer: .airports, id: "apt1", field: "runways.lightingSystem", value: "10")
      ]
    )
  }

  @Test
  func `drops a runway without a designator and keeps the others`() throws {
    let incomplete = Self.runway(designator: nil)
    let json = Self.airport(#""runways": [\#(incomplete), \#(Self.runway)]"#)
    let (airport, problems) = try Fixtures.record(Airport.self, json: json)

    #expect(airport?.runways.map(\.designator) == ["09"])
    #expect(problems == [.missing(layer: .airports, id: "apt1", field: "runways.designator")])
  }

  @Test
  func `reads zero lengths and distances as unknown`() throws {
    let runwayJSON = Self.runway(
      dimension: #"{"length": {"value": 0, "unit": 0}, "width": {"value": 30, "unit": 0}}"#,
      declaredDistance: #"{"tora": {"value": 0, "unit": 0}, "lda": {"value": 0, "unit": 0}}"#
    )
    let json = Self.airport(runway: runwayJSON)
    let (airport, problems) = try Fixtures.record(Airport.self, json: json)

    let runway = try #require(airport?.runways.only)
    #expect(runway.length == nil)
    #expect(runway.width == Measurement(value: 30, unit: .meters))
    #expect(runway.declaredDistances == Runway.DeclaredDistances())
    #expect(problems.isEmpty)
  }

  @Test
  func `reports a mass limit in a unit other than metric tons`() throws {
    let surfaceJSON = """
      {"composition": [2], "mainComposite": 2, "condition": 0,
       "mtow": {"value": 5700, "unit": 3}, "pcn": null}
      """
    let json = Self.airport(runway: Self.runway(surface: surfaceJSON))
    let (airport, problems) = try Fixtures.record(Airport.self, json: json)

    let surface = try #require(airport?.runways.only?.surface)
    #expect(surface.MTOW == nil && surface.PCN == nil)
    #expect(
      problems == [
        .invalid(layer: .airports, id: "apt1", field: "runways.surface.mtow.unit", value: "3")
      ]
    )
  }

  @Test
  func `reports a malformed pavement classification number`() throws {
    let surfaceJSON =
      #"{"composition": [1], "mainComposite": 1, "condition": 0, "pcn": "40/F/E/W/T"}"#
    let json = Self.airport(runway: Self.runway(surface: surfaceJSON))
    let (airport, problems) = try Fixtures.record(Airport.self, json: json)

    #expect(airport?.runways.only?.surface.PCN == nil)
    #expect(
      problems == [
        .invalid(layer: .airports, id: "apt1", field: "runways.surface.pcn", value: "40/F/E/W/T")
      ]
    )
  }

  @Test(arguments: [
    (
      "40/F/A/W/T",
      Runway.PCN(
        number: 40,
        pavementType: .flexible,
        subgradeStrength: .high,
        tirePressure: .unlimited,
        evaluation: .technical
      )
    ),
    (
      "80/r/b/x/u",
      Runway.PCN(
        number: 80,
        pavementType: .rigid,
        subgradeStrength: .medium,
        tirePressure: .high,
        evaluation: .usingAircraft
      )
    ),
    (
      "020/F/D/Z/T",
      Runway.PCN(
        number: 20,
        pavementType: .flexible,
        subgradeStrength: .ultraLow,
        tirePressure: .low,
        evaluation: .technical
      )
    )
  ])
  func `parses a pavement classification number`(text: String, PCN: Runway.PCN) {
    #expect(Runway.PCN(text: text) == PCN)
  }

  @Test(arguments: ["0/F/A/W/T", "201/F/A/W/T", "40/F/A/W", "40/X/A/W/T", "40-F-A-W-T"])
  func `rejects a malformed pavement classification number`(text: String) {
    #expect(Runway.PCN(text: text) == nil)
  }

  @Test
  func `renders filter criteria as query items`() {
    let filter = AirportFilter(
      common: CommonFilter(country: Locale.Region("CH")),
      types: [.internationalAirport, .airport],
      trafficTypes: [.IFR],
      requiresPPR: false,
      isPrivate: true,
      hasSkydiveActivity: true,
      isWinchOnly: false,
      fuelTypes: [.jetA1, .AVGAS],
      gliderTowing: [.winch],
      handlingFacilities: [.deIcing],
      passengerFacilities: [.customs, .bankOffice]
    )
    #expect(
      filter.queryItems == [
        URLQueryItem(name: "country", value: "CH"),
        URLQueryItem(name: "type", value: "0"),
        URLQueryItem(name: "type", value: "3"),
        URLQueryItem(name: "trafficType", value: "1"),
        URLQueryItem(name: "ppr", value: "false"),
        URLQueryItem(name: "private", value: "true"),
        URLQueryItem(name: "skydiveActivity", value: "true"),
        URLQueryItem(name: "servicesFuelType", value: "1"),
        URLQueryItem(name: "servicesFuelType", value: "3"),
        URLQueryItem(name: "servicesGliderTowing", value: "1"),
        URLQueryItem(name: "servicesHandlingFacility", value: "1"),
        URLQueryItem(name: "servicesPassengerFacility", value: "0"),
        URLQueryItem(name: "servicesPassengerFacility", value: "2")
      ]
    )
    #expect(AirportFilter().queryItems.isEmpty)
  }
}
