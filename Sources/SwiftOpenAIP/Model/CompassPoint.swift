/// One of the eight principal compass points, as used for wind directions.
public enum CompassPoint: Int, Sendable, Codable, CaseIterable {

  /// North.
  case north = 0

  /// Northeast.
  case northeast = 1

  /// East.
  case east = 2

  /// Southeast.
  case southeast = 3

  /// South.
  case south = 4

  /// Southwest.
  case southwest = 5

  /// West.
  case west = 6

  /// Northwest.
  case northwest = 7
}
