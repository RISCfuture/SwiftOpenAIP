import Foundation
import Testing

@testable import SwiftOpenAIP

@Suite
struct `Operating hours` {
  private static func day(_ fields: String) -> String {
    #"{"dayOfWeek": 2, "publicHolidaysExcluded": true, "remarks": "Note", \#(fields)}"#
  }

  private static func hours(_ day: String) throws -> (
    value: OperatingHours?, problems: [RecordProblem]
  ) {
    let raw = try Fixtures.raw(
      RawOperatingHours.self,
      json: #"{"operatingHours": [\#(day)], "remarks": "Summer only"}"#
    )
    return Fixtures.building { $0.operatingHours(raw, field: "hoursOfOperation") }
  }

  @Test(
    arguments: [
      (
        #""startTime": "00:00", "endTime": "00:00", "sunrise": false, "sunset": false, "byNotam": false"#,
        DailyHours.Period.between(
          start: TimeOfDay(hour: 0, minute: 0),
          end: TimeOfDay(hour: 0, minute: 0)
        )
      ),
      (
        #""startTime": "10:00", "sunrise": false, "sunset": true, "byNotam": false"#,
        .fromUntilSunset(TimeOfDay(hour: 10, minute: 0))
      ),
      (
        #""endTime": "18:30", "sunrise": true, "sunset": false, "byNotam": false"#,
        .sunriseUntil(TimeOfDay(hour: 18, minute: 30))
      ),
      (#""sunrise": true, "sunset": true, "byNotam": false"#, .sunriseToSunset),
      (#""sunrise": false, "sunset": false, "byNotam": true"#, .byNOTAM),
      (#""sunrise": false, "sunset": false, "byNotam": false"#, .unspecified)
    ]
  )
  func `reads each shape of a day's hours`(_ fields: String, _ period: DailyHours.Period) throws {
    let (hours, problems) = try Self.hours(Self.day(fields))
    #expect(
      hours
        == OperatingHours(
          schedule: [
            DailyHours(
              day: .wednesday,
              period: period,
              publicHolidaysExcluded: true,
              remarks: "Note"
            )
          ],
          remarks: "Summer only"
        )
    )
    #expect(problems.isEmpty)
  }

  @Test(
    arguments: [
      #""startTime": "10:00", "sunrise": true, "sunset": false, "byNotam": false"#,
      #""startTime": "10:00", "endTime": "12:00", "sunrise": false, "sunset": false, "byNotam": true"#,
      #""startTime": "10:00", "sunrise": false, "sunset": false, "byNotam": false"#,
      #""sunrise": true, "sunset": true, "byNotam": true"#
    ]
  )
  func `reports and omits a day whose flags and times don't form a period`(_ fields: String) throws
  {
    let (hours, problems) = try Self.hours(Self.day(fields))
    #expect(hours?.schedule?.isEmpty == true)
    #expect(problems.map(\.field) == ["hoursOfOperation.operatingHours"])
  }

  @Test
  func `reports and omits a day with an invalid time`() throws {
    let (hours, problems) = try Self.hours(
      Self.day(#""startTime": "24:00", "endTime": "06:00", "sunrise": false, "sunset": false"#)
    )
    #expect(hours?.schedule?.isEmpty == true)
    #expect(
      problems == [
        .invalid(
          layer: .airspaces,
          id: "rec",
          field: "hoursOfOperation.operatingHours.startTime",
          value: "24:00"
        )
      ]
    )
  }

  @Test
  func `reports and omits a day of the week outside Monday to Sunday`() throws {
    let (hours, problems) = try Self.hours(#"{"dayOfWeek": 7, "byNotam": true}"#)
    #expect(hours?.schedule?.isEmpty == true)
    #expect(problems.map(\.field) == ["hoursOfOperation.operatingHours.dayOfWeek"])
  }

  @Test(arguments: [#"{"remarks": "PPR"}"#, #"{"operatingHours": [], "remarks": "PPR"}"#])
  func `reads hours given only as remarks`(json: String) throws {
    let raw = try Fixtures.raw(RawOperatingHours.self, json: json)
    let (hours, problems) = Fixtures.building {
      $0.operatingHours(raw, field: "hoursOfOperation")
    }
    #expect(hours == OperatingHours(schedule: nil, remarks: "PPR"))
    #expect(problems.isEmpty)
  }

  @Test(arguments: [#"{}"#, #"{"operatingHours": []}"#])
  func `reads hours with neither a schedule nor remarks as none`(json: String) throws {
    let raw = try Fixtures.raw(RawOperatingHours.self, json: json)
    let (hours, problems) = Fixtures.building {
      $0.operatingHours(raw, field: "hoursOfOperation")
    }
    #expect(hours == nil)
    #expect(problems.isEmpty)
  }
}
