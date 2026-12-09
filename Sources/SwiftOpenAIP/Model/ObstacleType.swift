/// The kind of an ``Obstacle``. Raw values are OpenAIP's obstacle type codes.
public enum ObstacleType: Int, Sendable, Codable, CaseIterable {

  /// An obstacle that doesn't fall into a more specific kind.
  case obstacle = 0

  /// A chimney.
  case chimney = 1

  /// A building.
  case building = 2

  /// A wind turbine.
  case windTurbine = 3

  /// A tower.
  case tower = 4
}
