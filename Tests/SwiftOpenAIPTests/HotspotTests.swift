import Foundation
import Testing

@testable import SwiftOpenAIP

@Suite
struct `Hotspot records` {
  private static let pointJSON = #""geometry":{"type":"Point","coordinates":[8.5,47.5]}"#
  private static let elevationJSON = #""elevation":{"value":650,"unit":0,"referenceDatum":1}"#

  private func hotspot(_ extra: String) throws -> (record: Hotspot?, problems: [RecordProblem]) {
    try Fixtures.record(
      Hotspot.self,
      json:
        #"{"_id":"h1","name":"Test","country":"CH",\#(Self.pointJSON),\#(Self.elevationJSON),\#(extra)}"#
    )
  }

  @Test
  func `reads the fixture without problems`() throws {
    let (records, problems) = try Fixtures.records(Hotspot.self, fixture: "hot.json")
    #expect(records.count == 10)
    #expect(problems.isEmpty)
  }

  @Test
  func `reads every field of a record with wind requirements`() throws {
    let (records, _) = try Fixtures.records(Hotspot.self, fixture: "hot.json")
    let record = try #require(records.first { $0.id == "62614b131eacded7b7bbe1ba" })
    #expect(record.name == "LOECHERBERG1")
    #expect(record.type == .natural)
    #expect(record.reliability == .high)
    #expect(record.occurrence == .scheduledInterval)
    #expect(record.categories == [.hangGlider, .glider])
    #expect(record.countries == [Locale.Region("DE")])
    #expect(record.timesOfDay == [.noon, .morning])
    #expect(record.favorableTimesOfDay == [.morning])
    #expect(record.favorableWindDirections == [.southeast, .south, .southwest])
    #expect(record.requiredWindDirections == [.southeast, .south, .southwest])
    #expect(record.location.elevation != nil)
    #expect(record.geoidHeight != nil)
    #expect(record.createdAt != nil)
  }

  @Test
  func `reports an unknown code and keeps the record`() throws {
    let (record, problems) = try hotspot(#""type":7,"reliability":9,"category":[0,5]"#)
    #expect(record?.type == nil)
    #expect(record?.reliability == nil)
    #expect(record?.categories == [.glider])
    #expect(
      problems == [
        .invalid(layer: .hotspots, id: "h1", field: "type", value: "7"),
        .invalid(layer: .hotspots, id: "h1", field: "reliability", value: "9"),
        .invalid(layer: .hotspots, id: "h1", field: "category", value: "5")
      ]
    )
  }

  @Test
  func `reports unknown time of day and wind direction codes`() throws {
    let (record, problems) = try hotspot(
      #""timeOfDay":[2,5],"favTimeOfDay":[6],"favWindDirection":[8],"reqWindDirection":[3,-1]"#
    )
    #expect(record?.timesOfDay == [.noon])
    #expect(record?.favorableWindDirections.isEmpty == true)
    #expect(record?.requiredWindDirections == [.southeast])
    #expect(
      problems.compactMap(\.field) == [
        "timeOfDay", "favTimeOfDay", "favWindDirection", "reqWindDirection"
      ]
    )
  }

  @Test
  func `drops a record without geometry`() throws {
    let (records, problems) = try Fixtures.records(
      Hotspot.self,
      json: #"[{"_id":"h1","name":"Test"}]"#
    )
    #expect(records.isEmpty)
    #expect(problems.contains { $0.field == "geometry" })
  }
}

@Suite
struct `Hotspot filter` {
  @Test
  func `renders every set as sorted repeated items after the common criteria`() {
    let filter = HotspotFilter(
      common: CommonFilter(country: Locale.Region("AT")),
      types: [.artificial],
      reliabilities: [.veryHigh, .high],
      occurrences: [.nearlyConstant],
      categories: [.paraglider, .glider],
      timesOfDay: [.evening, .noon],
      favorableTimesOfDay: [.morning],
      favorableWindDirections: [.west, .north],
      requiredWindDirections: [.northeast]
    )
    #expect(
      filter.queryItems == [
        URLQueryItem(name: "country", value: "AT"),
        URLQueryItem(name: "type", value: "1"),
        URLQueryItem(name: "reliability", value: "2"),
        URLQueryItem(name: "reliability", value: "3"),
        URLQueryItem(name: "occurrence", value: "2"),
        URLQueryItem(name: "category", value: "0"),
        URLQueryItem(name: "category", value: "2"),
        URLQueryItem(name: "timeOfDay", value: "2"),
        URLQueryItem(name: "timeOfDay", value: "4"),
        URLQueryItem(name: "favTimeOfDay", value: "1"),
        URLQueryItem(name: "favWindDirection", value: "0"),
        URLQueryItem(name: "favWindDirection", value: "6"),
        URLQueryItem(name: "reqWindDirection", value: "1")
      ]
    )
  }

  @Test
  func `renders nothing for an empty filter`() {
    #expect(HotspotFilter().queryItems.isEmpty)
  }
}
