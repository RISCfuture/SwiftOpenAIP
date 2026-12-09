import Foundation
import Testing

@testable import SwiftOpenAIP

@Suite
struct `Record decoding` {
  private static func airport(_ id: String, name: String = "Zurich") -> String {
    #"{"_id": "\#(id)", "name": "\#(name)", "country": "CH", "geometry": {"type": "Point", "coordinates": [8.5, 47.4]}}"#
  }

  @Test
  func `reads a bare array, as in an export file`() throws {
    let (airports, problems) = try Fixtures.records(
      Airport.self,
      json: "[\(Self.airport("a1")), \(Self.airport("a2"))]"
    )
    #expect(airports.map(\.id) == ["a1", "a2"])
    #expect(problems.isEmpty)
  }

  @Test
  func `reads a page envelope, as the Core API returns`() throws {
    let json = #"""
      {"page": 2, "limit": 2, "totalCount": 5, "totalPages": 3, "nextPage": 3,
       "items": [\#(Self.airport("a3")), \#(Self.airport("a4"))]}
      """#
    let page = try Airport.page(from: Data(json.utf8), errorCallback: nil)
    #expect(page.page == 2)
    #expect(page.totalCount == 5)
    #expect(page.totalPages == 3)
    #expect(page.nextPage == 3)
    #expect(page.items.map(\.id) == ["a3", "a4"])
    #expect(try Airport.records(from: Data(json.utf8)).map(\.id) == ["a3", "a4"])
  }

  @Test
  func `rejects a bare array where a page is expected`() {
    #expect(throws: OpenAIPError.self) {
      try Airport.page(from: Data("[\(Self.airport("a1"))]".utf8), errorCallback: nil)
    }
  }

  @Test(arguments: ["not json", #"{"items": 3}"#, #""CH""#])
  func `rejects data that is not an array or page of records`(_ json: String) {
    #expect {
      try Airport.records(from: Data(json.utf8))
    } throws: { error in
      guard case .malformedJSON = error as? OpenAIPError else { return false }
      return true
    }
  }

  @Test
  func `reports an undecodable element and keeps its neighbours`() throws {
    let json = """
      [\(Self.airport("a1")), {"_id": "a2", "name": 5}, "airport", \(Self.airport("a4"))]
      """
    let (airports, problems) = try Fixtures.records(Airport.self, json: json)
    #expect(airports.map(\.id) == ["a1", "a4"])
    #expect(
      problems == [
        .undecodable(layer: .airports, index: 1), .undecodable(layer: .airports, index: 2)
      ]
    )
  }

  @Test
  func `gives the path to an undecodable value relative to the record`() throws {
    var errors = [any Error]()
    _ = try Airport.records(from: Data(#"[{"_id": "a1", "geometry": {"type": 1}}]"#.utf8)) {
      errors.append($0)
    }
    let error = try #require(errors.only as? OpenAIPRecordError)
    guard case let .undecodable(_, index, reason) = error else {
      Issue.record("Expected an undecodable record, got \(error)")
      return
    }
    #expect(index == 0)
    #expect(reason.hasPrefix(".geometry.type:"))
  }

  @Test
  func `reports a record without an identifier`() throws {
    let json = #"[{"name": "Nowhere", "geometry": {"type": "Point", "coordinates": [8.5, 47.4]}}]"#
    let (airports, problems) = try Fixtures.records(Airport.self, json: json)
    #expect(airports.isEmpty)
    #expect(problems == [.undecodable(layer: .airports, index: 0)])
  }

  @Test
  func `reads a single record, as the Core API returns by identifier`() throws {
    let airport = try Airport.record(from: Data(Self.airport("a9").utf8), errorCallback: nil)
    #expect(airport?.id == "a9")
  }

  @Test
  func `reads dates with and without fractional seconds`() {
    #expect(
      ValueParsing.date("2022-04-21T11:39:36.059Z")
        == Date(timeIntervalSince1970: 1_650_541_176.059)
    )
    #expect(ValueParsing.date("2022-04-21T11:39:36Z") == Date(timeIntervalSince1970: 1_650_541_176))
    #expect(ValueParsing.date("2022-04-21") == nil)
  }
}

@Suite
struct `Record code helpers` {
  @Test
  func `reports and omits codes no case has, keeping the rest`() {
    let (points, problems) = Fixtures.building(layer: .hotspots, id: "h1") {
      $0.codes([0, 9, 4], field: "favWindDirection") as [CompassPoint]
    }
    #expect(points == [.north, .south])
    #expect(
      problems == [.invalid(layer: .hotspots, id: "h1", field: "favWindDirection", value: "9")]
    )
  }

  @Test
  func `reports a missing required value but not a missing optional code`() {
    let (values, problems) = Fixtures.building {
      ($0.required(nil as String?, field: "name"), $0.code(nil, field: "type") as Weekday?)
    }
    #expect(values.0 == nil)
    #expect(values.1 == nil)
    #expect(problems == [.missing(layer: .airspaces, id: "rec", field: "name")])
  }
}
