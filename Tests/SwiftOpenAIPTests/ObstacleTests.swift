import Foundation
import Testing

@testable import SwiftOpenAIP

@Suite
struct `Obstacle records` {
  private static let minimal = """
    {"_id": "o1", "name": "Mast", "country": "CH",
     "geometry": {"type": "Point", "coordinates": [8.5, 47.25]},
     "elevation": {"value": 400, "unit": 0, "referenceDatum": 1}
    """

  @Test
  func `reads every record of a real export without problems`() throws {
    let (obstacles, problems) = try Fixtures.records(Obstacle.self, fixture: "obs.json")
    #expect(problems.isEmpty)
    #expect(obstacles.count == 10)
    #expect(Set(obstacles.compactMap(\.type)) == Set(ObstacleType.allCases))
  }

  @Test
  func `reads the fields of a tall building`() throws {
    let (obstacles, _) = try Fixtures.records(Obstacle.self, fixture: "obs.json")
    let bank = try #require(obstacles.first { $0.id == "68dc8fd3008a8d23bb77fdc6" })
    #expect(bank.name == "Union National Bank")
    #expect(bank.type == .building)
    #expect(bank.countries == [Locale.Region("AE")])
    #expect(bank.location.latitudeDeg == 24.49243)
    #expect(bank.location.longitudeDeg == 54.37555)
    #expect(bank.location.elevation == Measurement(value: 23, unit: .meters))
    #expect(bank.ellipsoidHeight == Measurement(value: -10, unit: .meters))
    #expect(bank.geoidHeight == Measurement(value: -33, unit: .meters))
    #expect(bank.height == Measurement(value: 80, unit: .meters))
    #expect(bank.OSMID == 344_265_081)
    #expect(bank.OSMTags.count == 8)
    #expect(bank.updatedAt == Date(timeIntervalSince1970: 1_796_088_342.151))
  }

  @Test
  func `keeps a tag whose value is an object as compact JSON text`() throws {
    let (obstacles, _) = try Fixtures.records(Obstacle.self, fixture: "obs.json")
    let church = try #require(obstacles.first { $0.id == "697ee94c9c339ad27ba7ed33" })
    #expect(church.OSMTags["ref:clochers"] == #"{"org":"72264"}"#)
  }

  @Test
  func `reports an unknown type and keeps the record`() throws {
    let (record, problems) = try Fixtures.record(
      Obstacle.self,
      json: Self.minimal + #", "type": 9}"#
    )
    #expect(record?.name == "Mast")
    #expect(record?.type == nil)
    #expect(problems == [.invalid(layer: .obstacles, id: "o1", field: "type", value: "9")])
  }

  @Test
  func `reports a height that isn't in meters above ground`() throws {
    let (record, problems) = try Fixtures.record(
      Obstacle.self,
      json: Self.minimal + #", "height": {"value": 50, "unit": 1, "referenceDatum": 0}}"#
    )
    #expect(record?.height == nil)
    #expect(problems == [.invalid(layer: .obstacles, id: "o1", field: "height.unit", value: "1")])

    let (_, datumProblems) = try Fixtures.record(
      Obstacle.self,
      json: Self.minimal + #", "height": {"value": 50, "unit": 0, "referenceDatum": 1}}"#
    )
    #expect(
      datumProblems == [
        .invalid(layer: .obstacles, id: "o1", field: "height.referenceDatum", value: "1")
      ]
    )
  }

  @Test
  func `reports an incomplete geoid elevation but keeps the part that is there`() throws {
    let (record, problems) = try Fixtures.record(
      Obstacle.self,
      json: Self.minimal + #", "elevationGeoid": {"hae": 12}}"#
    )
    #expect(record?.ellipsoidHeight == Measurement(value: 12, unit: .meters))
    #expect(record?.geoidHeight == nil)
    #expect(
      problems == [.missing(layer: .obstacles, id: "o1", field: "elevationGeoid.geoidHeight")]
    )
  }

  @Test
  func `drops a record without a name`() throws {
    let (record, problems) = try Fixtures.record(
      Obstacle.self,
      json: #"{"_id": "o2", "geometry": {"type": "Point", "coordinates": [1, 2]}}"#
    )
    #expect(record == nil)
    #expect(problems.contains(.missing(layer: .obstacles, id: "o2", field: "name")))
  }
}

@Suite
struct `Obstacle filter` {
  @Test
  func `renders the types sorted after the common criteria`() {
    let filter = ObstacleFilter(
      common: CommonFilter(country: Locale.Region("CH")),
      types: [.tower, .chimney]
    )
    #expect(
      filter.queryItems == [
        URLQueryItem(name: "country", value: "CH"),
        URLQueryItem(name: "type", value: "1"),
        URLQueryItem(name: "type", value: "4")
      ]
    )
  }

  @Test
  func `renders nothing for an empty filter`() {
    #expect(ObstacleFilter().queryItems.isEmpty)
  }
}
