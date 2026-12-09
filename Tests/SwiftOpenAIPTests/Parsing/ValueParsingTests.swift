import Foundation
import Testing

@testable import SwiftOpenAIP

@Suite
struct `Vertical limits` {
  @Test(
    arguments: [
      (0, 1, 0, VerticalLimit.ground),
      (0, 0, 0, .ground),
      (1500, 1, 0, .height(Measurement(value: 1500, unit: .feet))),
      (120, 0, 0, .height(Measurement(value: 120, unit: .meters))),
      (4000, 1, 1, .altitude(Measurement(value: 4000, unit: .feet))),
      (0, 1, 1, .altitude(Measurement(value: 0, unit: .feet))),
      (2000, 0, 1, .altitude(Measurement(value: 2000, unit: .meters))),
      (220, 6, 2, .flightLevel(220))
    ] as [(Double, Int, Int, VerticalLimit)]
  )
  func `maps each unit and datum pairing`(
    _ value: Double,
    _ unit: Int,
    _ datum: Int,
    _ expected: VerticalLimit
  ) {
    #expect(ValueParsing.verticalLimit(value: value, unit: unit, referenceDatum: datum) == expected)
  }

  @Test(
    arguments: [
      (195, 6, 1),
      (999, 6, 0),
      (10_000, 1, 2),
      (5, 2, 0),
      (100, 3, 1),
      (100, 1, 3),
      (95.5, 6, 2),
      (-5, 6, 2)
    ] as [(Double, Int, Int)]
  )
  func `rejects pairings that don't describe a limit`(_ value: Double, _ unit: Int, _ datum: Int) {
    #expect(ValueParsing.verticalLimit(value: value, unit: unit, referenceDatum: datum) == nil)
  }

  @Test
  func `reports an invalid pairing with its value, unit, and datum`() throws {
    let raw = try Fixtures.raw(
      RawVerticalLimit.self,
      json: #"{"value": 195, "unit": 6, "referenceDatum": 1}"#
    )
    let (limit, problems) = Fixtures.building { $0.verticalLimit(raw, field: "upperLimit") }
    #expect(limit == nil)
    #expect(
      problems == [
        .invalid(
          layer: .airspaces,
          id: "rec",
          field: "upperLimit",
          value: "195 unit 6 referenceDatum 1"
        )
      ]
    )
  }

  @Test
  func `reports a limit without a reference datum`() throws {
    let raw = try Fixtures.raw(RawVerticalLimit.self, json: #"{"value": 1500, "unit": 1}"#)
    let (limit, problems) = Fixtures.building { $0.verticalLimit(raw, field: "lowerLimit") }
    #expect(limit == nil)
    #expect(
      problems == [.missing(layer: .airspaces, id: "rec", field: "lowerLimit.referenceDatum")]
    )
  }
}

@Suite
struct `Frequency values` {
  @Test
  func `reads megahertz and kilohertz`() {
    #expect(
      ValueParsing.frequency("122.155", unit: 2) == Measurement(value: 122.155, unit: .megahertz)
    )
    #expect(ValueParsing.frequency("334.000", unit: 1) == Measurement(value: 334, unit: .kilohertz))
  }

  @Test(arguments: [("122.155", 0), ("122.155", 3), ("122,155", 2), ("", 2), ("-122.1", 2)])
  func `rejects an unknown unit or a malformed number`(_ text: String, _ unit: Int) {
    #expect(ValueParsing.frequency(text, unit: unit) == nil)
  }

  @Test
  func `reports a frequency without a value`() {
    let (frequency, problems) = Fixtures.building {
      $0.frequency(value: nil, unit: 2, field: "frequencies")
    }
    #expect(frequency == nil)
    #expect(problems == [.missing(layer: .airspaces, id: "rec", field: "frequencies.value")])
  }
}

@Suite
struct `DME channels` {
  @Test(arguments: [("85X", 85, DMEChannel.Band.X), ("106Y", 106, .Y), ("1X", 1, .X)])
  func `reads the number and band`(_ text: String, _ number: UInt8, _ band: DMEChannel.Band) {
    #expect(ValueParsing.channel(text) == DMEChannel(number: number, band: band))
  }

  @Test(arguments: ["0X", "127X", "85Z", "X85", "85", "1234X", "85x"])
  func `rejects a channel outside 1 to 126 or without a band`(_ text: String) {
    #expect(ValueParsing.channel(text) == nil)
  }
}

@Suite
struct `Times of day` {
  @Test(
    arguments: [
      ("00:00", TimeOfDay(hour: 0, minute: 0)),
      ("07:30", TimeOfDay(hour: 7, minute: 30)),
      ("23:59:59", TimeOfDay(hour: 23, minute: 59, second: 59))
    ]
  )
  func `reads hours, minutes, and optional seconds`(_ text: String, _ expected: TimeOfDay) {
    #expect(ValueParsing.timeOfDay(text) == expected)
  }

  @Test(arguments: ["24:00", "7:30", "12:60", "12:00:60", "12h00", ""])
  func `rejects a time that isn't a valid HH:mm`(_ text: String) {
    #expect(ValueParsing.timeOfDay(text) == nil)
  }
}

@Suite
struct `Countries` {
  @Test
  func `reads a single code or an array of codes`() throws {
    let single = try Fixtures.raw(RawCountries.self, json: #""CH""#)
    let several = try Fixtures.raw(RawCountries.self, json: #"["AT", "XK"]"#)
    let (countries, problems) = Fixtures.building {
      ($0.countries(single), $0.countries(several))
    }
    #expect(countries.0 == [Locale.Region("CH")])
    #expect(countries.1 == [Locale.Region("AT"), Locale.Region("XK")])
    #expect(problems.isEmpty)
  }

  @Test(arguments: ["ZZ", "ch", "CHE", "150"])
  func `reports and omits a code that isn't an ISO country`(_ code: String) throws {
    let raw = try Fixtures.raw(RawCountries.self, json: #"["DE", "\#(code)"]"#)
    let (countries, problems) = Fixtures.building { $0.countries(raw) }
    #expect(countries == [Locale.Region("DE")])
    #expect(problems == [.invalid(layer: .airspaces, id: "rec", field: "country", value: code)])
  }
}
