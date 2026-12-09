import Foundation
import Testing

@testable import SwiftOpenAIP

@Suite
struct `Point and polygon geometry` {
  @Test
  func `reads a point longitude first, with the elevation in meters`() throws {
    let geometry = try Fixtures.raw(
      RawPointGeometry.self,
      json: #"{"type": "Point", "coordinates": [8.5492, 47.4581]}"#
    )
    let elevation = try Fixtures.raw(
      RawElevation.self,
      json: #"{"value": 432, "unit": 0, "referenceDatum": 1}"#
    )
    let (location, problems) = Fixtures.building { $0.location(geometry, elevation: elevation) }
    #expect(
      location
        == Location(
          latitudeDeg: 47.4581,
          longitudeDeg: 8.5492,
          elevation: Measurement(value: 432, unit: .meters)
        )
    )
    #expect(problems.isEmpty)
  }

  @Test(arguments: [#"[47.4, 181.0]"#, #"[8.5]"#, #"[8.5, 47.4, 400]"#, #"[8.5, -91]"#])
  func `reports a point with the wrong number of axes or out of range`(_ coordinates: String) throws
  {
    let geometry = try Fixtures.raw(
      RawPointGeometry.self,
      json: #"{"type": "Point", "coordinates": \#(coordinates)}"#
    )
    let (location, problems) = Fixtures.building { $0.location(geometry, elevation: nil) }
    #expect(location == nil)
    #expect(problems.map(\.field) == ["geometry.coordinates"])
  }

  @Test
  func `reports and omits an elevation in another unit`() throws {
    let geometry = try Fixtures.raw(
      RawPointGeometry.self,
      json: #"{"type": "Point", "coordinates": [8.5, 47.4]}"#
    )
    let elevation = try Fixtures.raw(RawElevation.self, json: #"{"value": 1400, "unit": 1}"#)
    let (location, problems) = Fixtures.building { $0.location(geometry, elevation: elevation) }
    #expect(location == Location(latitudeDeg: 47.4, longitudeDeg: 8.5))
    #expect(
      problems == [.invalid(layer: .airspaces, id: "rec", field: "elevation.unit", value: "1")]
    )
  }

  @Test
  func `reads a polygon's outer ring and holes`() throws {
    let geometry = try Fixtures.raw(
      RawPolygonGeometry.self,
      json: #"""
        {"type": "Polygon", "coordinates": [
          [[0, 0], [10, 0], [10, 10], [0, 10], [0, 0]],
          [[4, 4], [6, 4], [6, 6], [4, 4]]
        ]}
        """#
    )
    let (polygon, problems) = Fixtures.building { $0.polygon(geometry) }
    let unwrapped = try #require(polygon)
    #expect(unwrapped.outerRing.count == 5)
    #expect(unwrapped.outerRing[1] == Location(latitudeDeg: 0, longitudeDeg: 10))
    #expect(unwrapped.holes.map(\.count) == [4])
    #expect(problems.isEmpty)
  }

  @Test(
    arguments: [
      #"[[[0, 0], [10, 0], [10, 10], [0, 10]]]"#,
      #"[[[0, 0], [10, 0], [0, 0]]]"#,
      #"[[[0, 0], [10, 0], [10, 95], [0, 0]]]"#,
      #"[]"#
    ]
  )
  func `reports a polygon with an open, short, or out-of-range ring`(_ coordinates: String) throws {
    let geometry = try Fixtures.raw(
      RawPolygonGeometry.self,
      json: #"{"type": "Polygon", "coordinates": \#(coordinates)}"#
    )
    let (polygon, problems) = Fixtures.building { $0.polygon(geometry) }
    #expect(polygon == nil)
    #expect(problems.map(\.field) == ["geometry.coordinates"])
  }

  @Test
  func `reports a geometry of the wrong type`() throws {
    let geometry = try Fixtures.raw(
      RawPolygonGeometry.self,
      json: #"{"type": "MultiPolygon", "coordinates": []}"#
    )
    let (polygon, problems) = Fixtures.building { $0.polygon(geometry) }
    #expect(polygon == nil)
    #expect(
      problems == [
        .invalid(layer: .airspaces, id: "rec", field: "geometry.type", value: "MultiPolygon")
      ]
    )
  }
}
