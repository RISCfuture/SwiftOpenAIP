/// A DME or TACAN channel, such as 85X.
public struct DMEChannel: Sendable, Codable, Hashable {

  /// The channel number, from 1 to 126.
  public let number: UInt8

  /// The channel's band.
  public let band: Band

  /**
   Creates a channel.

   - Parameters:
     - number: The channel number, from 1 to 126.
     - band: The channel's band.
   */
  public init(number: UInt8, band: Band) {
    self.number = number
    self.band = band
  }

  /// A DME channel band, which sets the spacing of the interrogation and reply pulse pairs.
  public enum Band: String, Sendable, Codable, CaseIterable {

    /// The X band.
    case X

    /// The Y band.
    case Y
  }
}
