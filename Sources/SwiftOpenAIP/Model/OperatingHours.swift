/// When a facility or area is open or active.
public struct OperatingHours: Sendable, Codable, Hashable {

  /**
   The hours for each day of the week that has any. Days that are not listed have none.

   `nil` if OpenAIP gives no schedule, only ``remarks``. That does not mean the facility or
   area is never open or active.
   */
  public let schedule: [DailyHours]?

  /// Remarks about the hours as a whole.
  public let remarks: String?

  /**
   Creates operating hours.

   - Parameters:
     - schedule: The hours for each day of the week that has any, or `nil` if the hours are
       given only in `remarks`.
     - remarks: Remarks about the hours as a whole.
   */
  public init(schedule: [DailyHours]?, remarks: String? = nil) {
    self.schedule = schedule
    self.remarks = remarks
  }
}

/// The hours of a single day of the week.
public struct DailyHours: Sendable, Codable, Hashable {

  /// The day of the week.
  public let day: Weekday

  /// When, during the day, the facility or area is open or active.
  public let period: Period

  /// Whether the hours do not apply on public holidays.
  public let publicHolidaysExcluded: Bool

  /// Remarks about the day's hours.
  public let remarks: String?

  /**
   Creates the hours of a day.

   - Parameters:
     - day: The day of the week.
     - period: When, during the day, the facility or area is open or active.
     - publicHolidaysExcluded: Whether the hours do not apply on public holidays.
     - remarks: Remarks about the day's hours.
   */
  public init(day: Weekday, period: Period, publicHolidaysExcluded: Bool, remarks: String? = nil) {
    self.day = day
    self.period = period
    self.publicHolidaysExcluded = publicHolidaysExcluded
    self.remarks = remarks
  }

  /// When, during a day, a facility or area is open or active. Times are UTC.
  public enum Period: Sendable, Codable, Hashable {

    /**
     From a start time to an end time. OpenAIP writes the whole day, H24, as 00:00 to 00:00.

     - Parameters:
       - start: The start time.
       - end: The end time.
     */
    case between(start: TimeOfDay, end: TimeOfDay)

    /// From a start time until sunset.
    case fromUntilSunset(TimeOfDay)

    /// From sunrise until an end time.
    case sunriseUntil(TimeOfDay)

    /// From sunrise to sunset.
    case sunriseToSunset

    /// As announced by NOTAM.
    case byNOTAM

    /// No times are given; the day's ``DailyHours/remarks`` describe the period.
    case unspecified
  }
}

/// A day of the week.
public enum Weekday: Int, Sendable, Codable, CaseIterable {

  /// Monday.
  case monday = 0

  /// Tuesday.
  case tuesday = 1

  /// Wednesday.
  case wednesday = 2

  /// Thursday.
  case thursday = 3

  /// Friday.
  case friday = 4

  /// Saturday.
  case saturday = 5

  /// Sunday.
  case sunday = 6
}

/// A time of day, in UTC.
public struct TimeOfDay: Sendable, Codable, Hashable {

  /// The hour, from 0 to 23.
  public let hour: UInt8

  /// The minute, from 0 to 59.
  public let minute: UInt8

  /// The second, from 0 to 59.
  public let second: UInt8

  /**
   Creates a time of day.

   - Parameters:
     - hour: The hour, from 0 to 23.
     - minute: The minute, from 0 to 59.
     - second: The second, from 0 to 59.
   */
  public init(hour: UInt8, minute: UInt8, second: UInt8 = 0) {
    self.hour = hour
    self.minute = minute
    self.second = second
  }
}
