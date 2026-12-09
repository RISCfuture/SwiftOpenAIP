import Foundation
import Testing

@testable import SwiftOpenAIP

@Suite
struct `Data sets` {
  private static let airports = #"""
    [{"_id": "apt1", "name": "Zurich", "geometry": {"type": "Point", "coordinates": [8.5, 47.4]}},
     {"_id": "apt2", "name": "Bern", "geometry": {"type": "Point", "coordinates": [7.5, 46.9]}},
     {"_id": "apt3", "name": "Basel", "geometry": {"type": "Point", "coordinates": [7.5, 47.6]}}]
    """#

  private static let reportingPoints = #"""
    [{"_id": "rp1", "name": "ECHO", "airports": ["apt3", "apt1", "gone"],
      "geometry": {"type": "Point", "coordinates": [8.6, 47.5]}}]
    """#

  @Test(
    arguments: [
      ("ch_apt.json", Layer.airports),
      ("us_rca.json", .RCAirfields),
      ("de_hgl.json", .hangGlidingSites),
      ("ch_raa.json", .RCAirfieldAirspaces),
      ("ch_sra.json", .specialRulesAreas),
      ("ch_sraa.json", .specialRulesAreaAirspaces),
      ("rpp.json", nil),
      ("ch_sraa_v1.txt", nil),
      ("ch_apt.geojson", nil),
      ("ch_apt", nil)
    ] as [(String, Layer?)]
  )
  func `tells the layer from an export filename`(_ filename: String, _ layer: Layer?) {
    #expect(Layer(exportFilename: filename) == layer)
  }

  @Test
  func `reads a directory's exports and ignores other files`() throws {
    let directory = FileManager.default.temporaryDirectory
      .appending(path: UUID().uuidString, directoryHint: .isDirectory)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: directory) }
    try Data(Self.airports.utf8).write(to: directory.appending(path: "ch_apt.json"))
    try Data(Self.reportingPoints.utf8).write(to: directory.appending(path: "ch_rpp.json"))
    try Data(contentsOf: Fixtures.url("asp.json")).write(
      to: directory.appending(path: "de_raa.json")
    )
    try Data(contentsOf: Fixtures.url("sra.json")).write(
      to: directory.appending(path: "ch_sra.json")
    )
    try Data(contentsOf: Fixtures.url("asp.json")).write(
      to: directory.appending(path: "ch_sraa.json")
    )
    try Data("not json".utf8).write(to: directory.appending(path: "ch_sra.geojson"))
    try Data("not json".utf8).write(to: directory.appending(path: "notes.txt"))

    let dataset = try OpenAIPDataset(directory: directory)
    #expect(dataset.airports.map(\.id) == ["apt1", "apt2", "apt3"])
    #expect(dataset.reportingPoints.map(\.id) == ["rp1"])
    #expect(dataset.RCAirfieldAirspaces.count == 16)
    #expect(dataset.specialRulesAreas.count == 3)
    #expect(dataset.specialRulesAreaAirspaces.count == 16)
    #expect(dataset.airspaces.isEmpty)
  }

  @Test
  func `rejects a file whose layer can't be told from its name`() {
    var dataset = OpenAIPDataset()
    #expect {
      try dataset.read(url: URL(fileURLWithPath: "/data/airports.json"))
    } throws: { error in
      guard case .unknownLayer(let filename) = error as? OpenAIPError else { return false }
      return filename == "airports.json"
    }
  }

  @Test
  func `resolves the airports a reporting point serves`() throws {
    var dataset = OpenAIPDataset()
    try dataset.read(data: Data(Self.airports.utf8), layer: .airports)
    try dataset.read(data: Data(Self.reportingPoints.utf8), layer: .reportingPoints)
    let point = try #require(dataset.reportingPoints.only)
    #expect(dataset.airports(for: point).map(\.id) == ["apt1", "apt3"])
  }
}
