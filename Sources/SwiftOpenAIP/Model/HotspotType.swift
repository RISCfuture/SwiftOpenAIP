/// Whether a hotspot is a natural or a man-made source of lift.
public enum HotspotType: Int, Sendable, Codable, CaseIterable {

  /// Terrain or land cover produces the lift.
  case natural = 0

  /// A man-made structure or activity produces the lift, such as a factory or a power plant.
  case artificial = 1
}
