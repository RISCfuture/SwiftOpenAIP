/**
 An area on the ground, bounded by an outer ring and optionally excluding holes.

 Rings are closed: the last position repeats the first.
 */
public struct Polygon: Sendable, Codable, Hashable {

  /// The ring enclosing the area.
  public let outerRing: [Location]

  /// Rings inside ``outerRing`` whose areas are excluded from the polygon.
  public let holes: [[Location]]

  /**
   Creates a polygon.

   - Parameters:
     - outerRing: The ring enclosing the area.
     - holes: Rings inside `outerRing` whose areas are excluded from the polygon.
   */
  public init(outerRing: [Location], holes: [[Location]] = []) {
    self.outerRing = outerRing
    self.holes = holes
  }
}
