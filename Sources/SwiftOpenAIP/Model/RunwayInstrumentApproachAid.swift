public import Foundation

extension Runway {

  /// A radio aid that serves instrument approaches to a runway direction, such as a localizer.
  public struct InstrumentApproachAid: Sendable, Codable, Hashable {

    /// The aid's identifier, such as `IZH`.
    public let identifier: String?

    /// The aid's frequency.
    public let frequency: Measurement<UnitFrequency>

    /// The paired DME or TACAN channel.
    public let channel: DMEChannel?

    /// Whether the aid is aligned with true rather than magnetic north.
    public let isAlignedTrueNorth: Bool

    /// The kind of aid. `nil` if its code is one this library doesn't know.
    public let type: AidType?

    /// When the aid is in service.
    public let hours: OperatingHours?

    /// Free-text remarks.
    public let remarks: String?

    /**
     Creates an instrument approach aid.

     - Parameters:
       - identifier: The aid's identifier.
       - frequency: The aid's frequency.
       - channel: The paired DME or TACAN channel.
       - isAlignedTrueNorth: Whether the aid is aligned with true rather than magnetic north.
       - type: The kind of aid.
       - hours: When the aid is in service.
       - remarks: Free-text remarks.
     */
    public init(
      identifier: String?,
      frequency: Measurement<UnitFrequency>,
      channel: DMEChannel? = nil,
      isAlignedTrueNorth: Bool = false,
      type: AidType?,
      hours: OperatingHours? = nil,
      remarks: String? = nil
    ) {
      self.identifier = identifier
      self.frequency = frequency
      self.channel = channel
      self.isAlignedTrueNorth = isAlignedTrueNorth
      self.type = type
      self.hours = hours
      self.remarks = remarks
    }

    /// A kind of instrument approach aid.
    public enum AidType: Int, Sendable, Codable, CaseIterable {

      /// An instrument landing system.
      case ILS = 0

      /// A localizer.
      case localizer = 1

      /// A localizer-type directional aid.
      case LDA = 2

      /// A locator, or compass locator: a low-powered NDB.
      case locator = 3

      /// Distance measuring equipment.
      case DME = 4

      /// A glide path.
      case glidePath = 5
    }
  }
}
