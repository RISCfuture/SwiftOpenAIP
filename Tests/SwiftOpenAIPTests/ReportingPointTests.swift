import Foundation
import Testing

@testable import SwiftOpenAIP

@Suite
struct `Reporting point records` {
  @Test
  func `reads every field of a fixture without problems`() throws {
    let (records, problems) = try Fixtures.records(ReportingPoint.self, fixture: "rpp.json")
    #expect(problems.isEmpty)
    #expect(records.count == 9)

    let point = try #require(records.first { $0.id == "629cc61af4b4089a578e2fd0" })
    #expect(point.name == "DACAN")
    #expect(point.isCompulsory == false)
    #expect(point.countries == [Locale.Region("AD")])
    #expect(point.location.latitudeDeg == 43.05833)
    #expect(point.location.longitudeDeg == 7.12833)
    #expect(point.location.elevation == Measurement(value: -2473, unit: .meters))
    #expect(point.geoidHeight == Measurement(value: 45.77250599999999, unit: .meters))
    #expect(point.airportIDs == ["626142781e911989f7b2c59a"])
    #expect(point.remarks == "Cannes VRP - DA {DACAN}")
    #expect(point.createdAt == Date(timeIntervalSince1970: 1_654_441_498.757))
    #expect(point.updatedAt != nil)
  }

  @Test
  func `keeps every airport a point serves and defaults to none`() throws {
    let (records, _) = try Fixtures.records(ReportingPoint.self, fixture: "rpp.json")
    let multi = try #require(records.first { $0.id == "629cc420f4b4089a578e2080" })
    #expect(multi.isCompulsory == true)
    #expect(multi.airportIDs.count == 3)
    #expect(multi.remarks == nil)

    let none = try #require(records.first { $0.id == "6526fb69b30d7a21e9fb6d04" })
    #expect(none.airportIDs.isEmpty)
  }

  @Test
  func `drops a record without a name and reports it`() throws {
    let (record, problems) = try Fixtures.record(
      ReportingPoint.self,
      json: #"{"_id": "rp2", "geometry": {"type": "Point", "coordinates": [8.5, 47.4]}}"#
    )
    #expect(record == nil)
    #expect(problems == [.missing(layer: .reportingPoints, id: "rp2", field: "name")])
  }

  @Test
  func `reports an incomplete geoid height and keeps the record`() throws {
    let (record, problems) = try Fixtures.record(
      ReportingPoint.self,
      json: """
        {"_id": "rp3", "name": "BRAVO", "country": "CH",
         "geometry": {"type": "Point", "coordinates": [8.5, 47.4]},
         "elevationGeoid": {"hae": 12.5}}
        """
    )
    #expect(record?.geoidHeight == nil)
    #expect(
      problems == [
        .missing(layer: .reportingPoints, id: "rp3", field: "elevationGeoid.geoidHeight")
      ]
    )
  }
}

@Suite
struct `Reporting point filter` {
  @Test
  func `adds the airport to the common criteria`() {
    #expect(ReportingPointFilter().queryItems.isEmpty)
    let filter = ReportingPointFilter(
      common: CommonFilter(country: Locale.Region("CH")),
      airportID: "626142781e911989f7b2c59a"
    )
    #expect(
      filter.queryItems == [
        URLQueryItem(name: "country", value: "CH"),
        URLQueryItem(name: "airport", value: "626142781e911989f7b2c59a")
      ]
    )
  }
}
