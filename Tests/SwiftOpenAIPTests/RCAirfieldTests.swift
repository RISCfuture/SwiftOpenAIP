import Foundation
import Testing

@testable import SwiftOpenAIP

@Suite
struct `RC airfield records` {
  private static let minimalJSON = """
    {"_id": "a1", "name": "Field", "country": "DE",
     "geometry": {"type": "Point", "coordinates": [12.5, 48.25]},
     "elevation": {"value": 470, "unit": 0, "referenceDatum": 1}
    """

  private func record(adding extra: String = "") throws -> (RCAirfield?, [RecordProblem]) {
    try Fixtures.record(RCAirfield.self, json: Self.minimalJSON + extra + "}")
  }

  @Test
  func `reads the fixture without problems`() throws {
    let (records, problems) = try Fixtures.records(RCAirfield.self, fixture: "rca.json")
    #expect(records.count == 13)
    #expect(problems.isEmpty)
  }

  @Test
  func `reads a fully described airfield`() throws {
    let (records, _) = try Fixtures.records(RCAirfield.self, fixture: "rca.json")
    let field = try #require(records.first { $0.id == "667827c3eb2c3802ad565703" })
    #expect(field.name == "MFG Steinhöring e.V.")
    #expect(field.countries == [Locale.Region("DE")])
    #expect(field.location.latitudeDeg == 48.05814)
    #expect(field.location.longitudeDeg == 12.07929)
    #expect(field.location.elevation == Measurement(value: 470, unit: .meters))
    #expect(field.geoidHeight == Measurement(value: 45, unit: .meters))
    #expect(!field.allowsElectric && !field.allowsCombustion && !field.allowsTurbine)
    #expect(field.permittedAltitude == .height(Measurement(value: 120, unit: .meters)))
    #expect(
      field.images == [
        Image(
          filename: "667827c3eb2c3802ad565703_1719166098677.jpeg",
          description: "Club house and parking area"
        )
      ]
    )
    #expect(field.OSMID == 182_989_546)
    #expect(field.OSMTags["sport"] == "model_aerodrome")
    #expect(field.OSMUpdatedAt != nil)
    #expect(field.updatedAt != nil)
  }

  @Test
  func `reads operator, aircraft kinds, remarks and hours remarks`() throws {
    let (records, _) = try Fixtures.records(RCAirfield.self, fixture: "rca.json")
    let field = try #require(records.first { $0.id == "6a57976ab3cd1ce48f1dea58" })
    #expect(field.operatorName == "Aero Club Emmerich, abt. Modellflug")
    #expect(field.allowsElectric && field.allowsCombustion && !field.allowsTurbine)
    #expect(field.permittedAltitude == .height(Measurement(value: 800, unit: .meters)))
    #expect(field.hours?.schedule == nil)
    #expect(field.hours?.remarks?.hasPrefix("Weekends mostly") == true)
    #expect(field.remarks?.hasPrefix("No flying above rail tracks") == true)
    #expect(field.OSMID == nil)
  }

  @Test
  func `reads a permitted altitude in feet`() throws {
    let (records, _) = try Fixtures.records(RCAirfield.self, fixture: "rca.json")
    let field = try #require(records.first { $0.id == "67dda59eef67dbd6351f5a46" })
    #expect(field.permittedAltitude == .height(Measurement(value: 400, unit: .feet)))
    #expect(field.allowsTurbine)
    #expect(field.geoidHeight == nil)
  }

  @Test
  func `reports an invalid permitted altitude and keeps the record`() throws {
    let (field, problems) = try record(
      adding: #", "permittedAltitude": {"value": 120, "unit": 6, "referenceDatum": 0}"#
    )
    #expect(field?.name == "Field")
    #expect(field?.permittedAltitude == nil)
    #expect(problems.map(\.field) == ["permittedAltitude"])
  }

  @Test
  func `reports an image without a filename and keeps the others`() throws {
    let (field, problems) = try record(
      adding: #", "images": [{"description": "x"}, {"filename": "a.jpeg"}]"#
    )
    #expect(field?.images == [Image(filename: "a.jpeg")])
    #expect(problems.map(\.field) == ["images.filename"])
  }

  @Test
  func `drops a record without a geometry`() throws {
    let (field, problems) = try Fixtures.record(
      RCAirfield.self,
      json: #"{"_id": "a1", "name": "Field", "country": "DE"}"#
    )
    #expect(field == nil)
    #expect(problems.contains { $0.field == "geometry" })
  }
}

@Suite
struct `RC airfield filter` {
  @Test
  func `renders only the criteria that are set`() {
    #expect(RCAirfieldFilter().queryItems.isEmpty)
    let filter = RCAirfieldFilter(
      common: CommonFilter(country: Locale.Region("BE")),
      allowsCombustion: true,
      allowsElectric: false
    )
    #expect(
      filter.queryItems == [
        URLQueryItem(name: "country", value: "BE"),
        URLQueryItem(name: "combustion", value: "true")
      ]
    )
  }
}
