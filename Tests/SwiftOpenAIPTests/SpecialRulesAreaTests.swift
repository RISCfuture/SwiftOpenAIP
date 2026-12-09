import Foundation
import Testing

@testable import SwiftOpenAIP

@Suite
struct `Special rules area records` {
  private static let fixture = "sra.json"
  private static let dateFormat = Date.ISO8601FormatStyle(includingFractionalSeconds: true)

  private func area(_ extra: String) throws -> (
    record: SpecialRulesArea?, problems: [RecordProblem]
  ) {
    try Fixtures.record(
      SpecialRulesArea.self,
      json: #"""
        {"_id":"s1","name":"TEST","country":"CH",
         "geometry":{"type":"Polygon","coordinates":[[[8,47],[9,47],[9,48],[8,47]]]}\#(extra)}
        """#
    )
  }

  @Test
  func `reads the fixture without problems`() throws {
    let (records, problems) = try Fixtures.records(SpecialRulesArea.self, fixture: Self.fixture)
    #expect(records.count == 3)
    #expect(problems.isEmpty)
  }

  @Test
  func `reads every field of an area with a hole`() throws {
    let (records, _) = try Fixtures.records(SpecialRulesArea.self, fixture: Self.fixture)
    let area = try #require(records.first { $0.id == "6a7c8d567422306cca6ed7f1" })
    #expect(area.name == "VALL'AMBRÒSA EST")
    #expect(area.type == .environmentalProtectionZone)
    #expect(area.countries == [Locale.Region("CH")])
    #expect(area.boundary.outerRing.count == 5)
    #expect(area.boundary.holes.map(\.count) == [4])
    #expect(area.activeFrom == (try Self.dateFormat.parse("1994-10-01T00:00:00.000Z")))
    #expect(area.remarks?.hasPrefix("No off-airport takeoffs and landings.") == true)
    #expect(area.createdAt != nil)
  }

  @Test
  func `reports an unknown type and keeps the area`() throws {
    let (record, problems) = try area(#","type":3"#)
    #expect(record != nil)
    #expect(record?.type == nil)
    #expect(problems == [.invalid(layer: .specialRulesAreas, id: "s1", field: "type", value: "3")])
  }

  @Test
  func `reports a missing type and keeps the area`() throws {
    let (record, problems) = try area("")
    #expect(record != nil)
    #expect(problems == [.missing(layer: .specialRulesAreas, id: "s1", field: "type")])
  }
}

@Suite
struct `Special rules area filter` {
  @Test
  func `renders the types as sorted repeated items after the common criteria`() {
    let filter = SpecialRulesAreaFilter(
      common: CommonFilter(country: Locale.Region("CH")),
      types: [.specialUseZone, .environmentalProtectionZone]
    )
    #expect(
      filter.queryItems == [
        URLQueryItem(name: "country", value: "CH"),
        URLQueryItem(name: "type", value: "0"),
        URLQueryItem(name: "type", value: "2")
      ]
    )
  }
}
