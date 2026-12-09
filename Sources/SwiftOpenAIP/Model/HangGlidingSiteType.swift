/// What pilots do at a site.
public enum HangGlidingSiteType: Int, Sendable, Codable, CaseIterable {

  /// Pilots launch from the site.
  case takeOff = 0

  /// Pilots land at the site.
  case landing = 1
}
