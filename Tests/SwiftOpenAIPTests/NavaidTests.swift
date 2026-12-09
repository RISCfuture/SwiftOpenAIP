import Foundation
import Testing

@testable import SwiftOpenAIP

@Suite
struct `Navaid records` {
  private static let minimal = """
    {"_id": "n1", "name": "TEST", "country": "CH",
     "geometry": {"type": "Point", "coordinates": [8.5, 47.4]},
     "elevation": {"value": 400, "unit": 0, "referenceDatum": 1}
    """

  @Test
  func `reads the fixture without problems`() throws {
    let (navaids, problems) = try Fixtures.records(Navaid.self, fixture: "nav.json")
    #expect(problems.isEmpty)
    #expect(navaids.count == 14)
    #expect(Set(navaids.compactMap(\.type)) == Set(NavaidType.allCases))
  }

  @Test
  func `reads an NDB's kilohertz frequency, channel, and range`() throws {
    let (navaids, _) = try Fixtures.records(Navaid.self, fixture: "nav.json")
    let booie = try #require(navaids.first { $0.identifier == "BO" })
    #expect(booie.name == "BOOIE")
    #expect(booie.type == .NDB)
    #expect(booie.countries == [Locale.Region("US")])
    #expect(booie.frequency == Measurement(value: 221, unit: .kilohertz))
    #expect(booie.channel == DMEChannel(number: 52, band: .X))
    #expect(booie.range == Measurement(value: 25, unit: .nauticalMiles))
    #expect(booie.magneticDeclination == Measurement(value: -7, unit: .degrees))
    #expect(booie.isAlignedTrueNorth == false)
    #expect(booie.geoidHeight == Measurement(value: -32, unit: .meters))
    #expect(booie.location.elevation == Measurement(value: 476, unit: .meters))
    #expect(booie.remarks == "NDB UNMONITORED WHEN ATCT CLOSED.")
    #expect(booie.hours?.schedule?.count == 7)
  }

  @Test
  func `reads a VOR's megahertz frequency`() throws {
    let (navaids, _) = try Fixtures.records(Navaid.self, fixture: "nav.json")
    let hamburg = try #require(navaids.first { $0.identifier == "HAM" })
    #expect(hamburg.type == .DVORTAC)
    #expect(hamburg.frequency == Measurement(value: 113.1, unit: .megahertz))
    #expect(hamburg.location.longitudeDeg == 10.205)
    #expect(hamburg.createdAt != nil)
  }

  @Test
  func `reports an unknown type and keeps the record`() throws {
    let (record, problems) = try Fixtures.record(
      Navaid.self,
      json: "\(Self.minimal), \"type\": 9}"
    )
    #expect(record?.type == nil)
    #expect(record?.name == "TEST")
    #expect(problems == [.invalid(layer: .navaids, id: "n1", field: "type", value: "9")])
  }

  @Test
  func `reports an invalid identifier and channel and keeps the record`() throws {
    let (record, problems) = try Fixtures.record(
      Navaid.self,
      json: "\(Self.minimal), \"type\": 4, \"identifier\": \"SUC 112\", \"channel\": \"00X\"}"
    )
    #expect(record?.identifier == nil)
    #expect(record?.channel == nil)
    #expect(record?.type == .VOR_DME)
    #expect(problems.map(\.field) == ["identifier", "channel"])
  }

  @Test
  func `reports a frequency unit that is not kilohertz or megahertz`() throws {
    let (record, problems) = try Fixtures.record(
      Navaid.self,
      json: "\(Self.minimal), \"frequency\": {\"value\": \"113.100\", \"unit\": 3}}"
    )
    #expect(record?.frequency == nil)
    #expect(problems.map(\.field) == ["frequency"])
  }

  @Test
  func `keeps a range in the unit it is given`() throws {
    let (record, problems) = try Fixtures.record(
      Navaid.self,
      json: "\(Self.minimal), \"range\": {\"value\": 25, \"unit\": 0}}"
    )
    #expect(record?.range == Measurement(value: 25, unit: .meters))
    #expect(problems.isEmpty)
  }

  @Test
  func `drops a record without a name`() throws {
    let (record, problems) = try Fixtures.record(
      Navaid.self,
      json: """
        {"_id": "n2", "country": "CH", "geometry": {"type": "Point", "coordinates": [8, 47]},
         "elevation": {"value": 1, "unit": 0, "referenceDatum": 1}}
        """
    )
    #expect(record == nil)
    #expect(problems == [.missing(layer: .navaids, id: "n2", field: "name")])
  }
}

@Suite
struct `Navaid filter` {
  @Test
  func `renders types in code order and the true north flag`() {
    let filter = NavaidFilter(
      common: CommonFilter(country: Locale.Region("DE")),
      types: [.VORTAC, .NDB],
      isAlignedTrueNorth: true
    )
    #expect(
      filter.queryItems == [
        URLQueryItem(name: "country", value: "DE"),
        URLQueryItem(name: "type", value: "2"),
        URLQueryItem(name: "type", value: "5"),
        URLQueryItem(name: "alignedTrueNorth", value: "true")
      ]
    )
  }

  @Test
  func `renders nothing when no criterion is set`() {
    #expect(NavaidFilter().queryItems.isEmpty)
  }
}
