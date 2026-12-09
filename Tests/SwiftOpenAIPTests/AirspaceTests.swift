import Foundation
import Testing

@testable import SwiftOpenAIP

@Suite
struct `Airspace records` {
  private static let fixture = "asp.json"
  private static let dateFormat = Date.ISO8601FormatStyle(includingFractionalSeconds: true)

  private static func fixtureAirspace(_ id: String) throws -> Airspace {
    let (records, problems) = try Fixtures.records(Airspace.self, fixture: fixture)
    #expect(problems.isEmpty)
    return try #require(records.first { $0.id == id })
  }

  private static func date(_ text: String) throws -> Date {
    try dateFormat.parse(text)
  }

  /// A minimal valid airspace record with `fields` (JSON members) added or replacing its own.
  private static func json(_ fields: [String: String] = [:]) -> String {
    let base = [
      "_id": #""asp1""#,
      "name": #""TEST""#,
      "type": "1",
      "icaoClass": "8",
      "activity": "0",
      "country": #""CH""#,
      "geometry": #"{"type": "Polygon", "coordinates": [[[8, 47], [9, 47], [9, 48], [8, 47]]]}"#,
      "upperLimit": #"{"value": 100, "unit": 6, "referenceDatum": 2}"#,
      "lowerLimit": #"{"value": 0, "unit": 1, "referenceDatum": 0}"#
    ]
    let members = base.merging(fields) { $1 }.map { #""\#($0.key)": \#($0.value)"# }
    return "{\(members.joined(separator: ", "))}"
  }

  @Test
  func `reads every fixture record without problems`() throws {
    let (records, problems) = try Fixtures.records(Airspace.self, fixture: Self.fixture)
    #expect(problems.isEmpty)
    #expect(records.count == 16)
  }

  @Test
  func `reads a temporary restricted area`() throws {
    let airspace = try Self.fixtureAirspace("6ad711767ed56a8bdfc821a3")
    #expect(airspace.name == "ZRT PEGOUD")
    #expect(airspace.type == .restricted)
    #expect(airspace.ICAOClass == .unclassified)
    #expect(airspace.activity == SwiftOpenAIP.Airspace.Activity.none)
    #expect(airspace.activatedOnDemand)
    #expect(airspace.activatedByNOTAM)
    #expect(!airspace.activatedOnRequest)
    #expect(airspace.countries == [Locale.Region("FR")])
    #expect(airspace.upperLimit == .flightLevel(105))
    #expect(airspace.lowerLimit == .height(Measurement(value: 2000, unit: .feet)))
    #expect(airspace.activeFrom == (try Self.date("2026-12-01T07:00:00.000Z")))
    #expect(airspace.activeUntil == (try Self.date("2027-02-23T23:59:00.000Z")))
    #expect(airspace.remarks == "AIP SUP 226/26")
    #expect(airspace.hours?.schedule?.count == 7)
    #expect(airspace.boundary.outerRing.first?.longitudeDeg == 6.33917)
  }

  @Test
  func `reads frequencies and transponder settings`() throws {
    let TMZ = try Self.fixtureAirspace("67dbee12a7f2a48e4ee054ec")
    #expect(TMZ.type == .TMZ)
    #expect(TMZ.ICAOClass == .E)
    #expect(TMZ.upperLimit == .altitude(Measurement(value: 5000, unit: .feet)))
    #expect(
      TMZ.frequencies == [
        .init(
          value: Measurement(value: 123.3, unit: .megahertz),
          name: "NORDHOLZ RADAR",
          isPrimary: true
        )
      ]
    )
    #expect(TMZ.transponderSettings == [.init(code: "4460", isPrimary: true)])

    let FIS = try Self.fixtureAirspace("67dbf09ba7f2a48e4ee0b185")
    #expect(FIS.type == .FISSector)
    #expect(FIS.transponderSettings.only?.isPrimary == false)
    #expect(FIS.transponderSettings.only?.remarks?.hasPrefix("Transpondercode") == true)
  }

  @Test
  func `reads the upper limit maximum`() throws {
    let airspace = try Self.fixtureAirspace("6ad9db7895a8a4ade418af81")
    #expect(airspace.activity == .hangGlidingAndParagliding)
    #expect(airspace.lowerLimit == .ground)
    #expect(airspace.upperLimitMaximum == .altitude(Measurement(value: 1650, unit: .feet)))
    #expect(airspace.lowerLimitMinimum == nil)
  }

  @Test
  func `reports unknown codes and keeps the record`() throws {
    let (record, problems) = try Fixtures.record(
      Airspace.self,
      json: Self.json(["type": "37", "icaoClass": "7", "activity": "9"])
    )
    let airspace = try #require(record)
    #expect(airspace.type == nil)
    #expect(airspace.ICAOClass == nil)
    #expect(airspace.activity == nil)
    #expect(
      problems == [
        .invalid(layer: .airspaces, id: "asp1", field: "type", value: "37"),
        .invalid(layer: .airspaces, id: "asp1", field: "icaoClass", value: "7"),
        .invalid(layer: .airspaces, id: "asp1", field: "activity", value: "9")
      ]
    )
  }

  @Test
  func `reports a limit whose unit and datum don't combine and keeps the record`() throws {
    let (record, problems) = try Fixtures.record(
      Airspace.self,
      json: Self.json(["upperLimit": #"{"value": 195, "unit": 6, "referenceDatum": 1}"#])
    )
    #expect(try #require(record).upperLimit == nil)
    #expect(problems.map(\.field) == ["upperLimit"])
  }

  @Test
  func `drops transponder settings with an invalid code or no primary flag`() throws {
    let (record, problems) = try Fixtures.record(
      Airspace.self,
      json: Self.json([
        "transponderSettings": #"""
        [{"code": "7800", "primary": true}, {"code": "0021"},
         {"code": "123", "primary": true}, {"code": "7000", "primary": false}]
        """#
      ])
    )
    #expect(try #require(record).transponderSettings == [.init(code: "7000", isPrimary: false)])
    #expect(
      problems == [
        .invalid(layer: .airspaces, id: "asp1", field: "transponderSettings.code", value: "7800"),
        .missing(layer: .airspaces, id: "asp1", field: "transponderSettings.primary"),
        .invalid(layer: .airspaces, id: "asp1", field: "transponderSettings.code", value: "123")
      ]
    )
  }

  @Test
  func `drops frequencies without a value or in kilohertz`() throws {
    let (record, problems) = try Fixtures.record(
      Airspace.self,
      json: Self.json([
        "frequencies": #"""
        [{"0": "{", "primary": false, "unit": 2}, {"value": "123.625", "unit": 1},
         {"value": "129.900", "unit": 2}]
        """#
      ])
    )
    #expect(
      try #require(record).frequencies == [
        .init(value: Measurement(value: 129.9, unit: .megahertz))
      ]
    )
    #expect(
      problems == [
        .missing(layer: .airspaces, id: "asp1", field: "frequencies.value"),
        .invalid(layer: .airspaces, id: "asp1", field: "frequencies.unit", value: "1")
      ]
    )
  }
}

@Suite
struct `Airspace query criteria` {
  @Test
  func `renders no criteria by default`() {
    #expect(AirspaceFilter().queryItems.isEmpty)
  }

  @Test
  func `renders codes in order and only the flags that are set`() {
    let filter = AirspaceFilter(
      common: CommonFilter(country: Locale.Region("DE")),
      types: [.TMZ, .CTR],
      ICAOClasses: [.unclassified, .D],
      activities: [.parachuting],
      activatedOnDemand: true,
      activatedByNOTAM: false,
      complianceRequested: true
    )
    #expect(
      filter.queryItems == [
        URLQueryItem(name: "country", value: "DE"),
        URLQueryItem(name: "type", value: "4"),
        URLQueryItem(name: "type", value: "5"),
        URLQueryItem(name: "icaoClass", value: "3"),
        URLQueryItem(name: "icaoClass", value: "8"),
        URLQueryItem(name: "activity", value: "1"),
        URLQueryItem(name: "onDemand", value: "true"),
        URLQueryItem(name: "requestCompliance", value: "true")
      ]
    )
  }
}
