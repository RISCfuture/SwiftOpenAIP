import Foundation
import Testing

@testable import SwiftOpenAIP

@Suite
struct `Hang gliding site parsing` {
  private static let königstuhlID = "629210271af44633bbed95dd"
  private static let laBajadaID = "691b8070b47e5cd40fd83ff9"

  @Test
  func `reads the fixture without problems`() throws {
    let (sites, problems) = try Fixtures.records(HangGlidingSite.self, fixture: "hgl.json")
    #expect(problems.isEmpty)
    #expect(sites.count == 12)
  }

  @Test
  func `reads every field of a site`() throws {
    let (sites, _) = try Fixtures.records(HangGlidingSite.self, fixture: "hgl.json")
    let site = try #require(sites.first { $0.id == Self.königstuhlID })
    #expect(site.name == "KÖNIGSTUHL")
    #expect(site.type == .takeOff)
    #expect(site.categories == [.paraglider, .fixedWing])
    #expect(site.access == [.car, .hike, .shuttleBus])
    #expect(site.isCertified == true)
    #expect(site.suitableWindDirections == [.west])
    #expect(site.countries == [Locale.Region("DE")])
    #expect(site.location.latitudeDeg == 49.40394)
    #expect(site.location.longitudeDeg == 8.72715)
    #expect(site.location.elevation == Measurement(value: 552, unit: .meters))
    #expect(site.geoidHeight?.converted(to: .meters).value == 48.06654998759413)
    #expect(site.createdAt != nil)
    #expect(site.updatedAt != nil)
  }

  @Test
  func `reads remarks and omits absent lists`() throws {
    let (sites, _) = try Fixtures.records(HangGlidingSite.self, fixture: "hgl.json")
    let site = try #require(sites.first { $0.id == Self.laBajadaID })
    #expect(site.remarks?.hasPrefix("Ridge soarable") == true)
    let landing = try #require(sites.first { $0.type == .landing })
    #expect(landing.access.isEmpty)
    #expect(landing.suitableWindDirections.isEmpty)
    #expect(landing.remarks == nil)
  }

  @Test
  func `reports an unknown code and keeps the record`() throws {
    let (record, problems) = try Fixtures.record(
      HangGlidingSite.self,
      json: """
        {"_id": "a", "name": "Hill", "country": "DE", "type": 7, "category": [0, 4], "access": [9, \
        3],
         "suitableWindDirection": [8, 2],
         "geometry": {"type": "Point", "coordinates": [8, 49]},
         "elevation": {"value": 10, "unit": 0, "referenceDatum": 1}}
        """
    )
    let site = try #require(record)
    #expect(site.type == nil)
    #expect(site.categories == [.paraglider])
    #expect(site.access == [.car])
    #expect(site.suitableWindDirections == [.east])
    #expect(
      problems == [
        .invalid(layer: .hangGlidingSites, id: "a", field: "type", value: "7"),
        .invalid(layer: .hangGlidingSites, id: "a", field: "category", value: "4"),
        .invalid(layer: .hangGlidingSites, id: "a", field: "access", value: "9"),
        .invalid(layer: .hangGlidingSites, id: "a", field: "suitableWindDirection", value: "8")
      ]
    )
  }

  @Test
  func `drops a site without a name`() throws {
    let (record, problems) = try Fixtures.record(
      HangGlidingSite.self,
      json: """
        {"_id": "a", "country": "DE", "geometry": {"type": "Point", "coordinates": [8, 49]},
         "elevation": {"value": 10, "unit": 0, "referenceDatum": 1}}
        """
    )
    #expect(record == nil)
    #expect(problems == [.missing(layer: .hangGlidingSites, id: "a", field: "name")])
  }

  @Test
  func `reads images`() throws {
    let (record, problems) = try Fixtures.record(
      HangGlidingSite.self,
      json: """
        {"_id": "a", "name": "Hill", "country": "DE",
         "geometry": {"type": "Point", "coordinates": [8, 49]},
         "elevation": {"value": 10, "unit": 0, "referenceDatum": 1},
         "images": [{"filename": "x.jpg", "description": "Launch"}]}
        """
    )
    #expect(problems.isEmpty)
    #expect(record?.images == [Image(filename: "x.jpg", description: "Launch")])
  }
}

@Suite
struct `Hang gliding site filter` {
  @Test
  func `renders nothing for an empty filter`() {
    #expect(HangGlidingSiteFilter().queryItems.isEmpty)
  }

  @Test
  func `renders sets in sorted order after the common criteria`() {
    let filter = HangGlidingSiteFilter(
      common: CommonFilter(country: Locale.Region("NO")),
      types: [.landing, .takeOff],
      categories: [.fixedWing],
      access: [.car, .hike],
      isCertified: false,
      suitableWindDirections: [.west, .north]
    )
    #expect(
      filter.queryItems == [
        URLQueryItem(name: "country", value: "NO"),
        URLQueryItem(name: "type", value: "0"),
        URLQueryItem(name: "type", value: "1"),
        URLQueryItem(name: "category", value: "1"),
        URLQueryItem(name: "access", value: "0"),
        URLQueryItem(name: "access", value: "3"),
        URLQueryItem(name: "suitableWindDirection", value: "0"),
        URLQueryItem(name: "suitableWindDirection", value: "6")
      ]
    )
  }
}
