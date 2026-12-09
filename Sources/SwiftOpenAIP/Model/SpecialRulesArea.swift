public import Foundation

/**
 An area on the ground where special rules apply to aircraft, such as a nature reserve where
 off-airport landings are prohibited.

 The rules themselves are given in ``remarks``. OpenAIP also publishes each area as an
 ``Airspace``, with vertical limits; see ``Layer/specialRulesAreaAirspaces``.
 */
public struct SpecialRulesArea: OpenAIPRecord {

  /// The filter that narrows a Core API query for records of this type.
  public typealias Filter = SpecialRulesAreaFilter

  /// ``Layer/specialRulesAreas``.
  public static let layer = Layer.specialRulesAreas

  /// Reads special rules areas from JSON.
  public static let parser = RecordParser<Self>()

  /// OpenAIP's identifier for the record.
  public let id: String

  /// The name.
  public let name: String

  /// The purpose of the area. `nil` if OpenAIP's code is missing or unknown.
  public let type: SpecialRulesAreaType?

  /// The area's boundary. Some exports simplify it, with fewer points than the Core API gives.
  public let boundary: Polygon

  /// The countries the area is in.
  public let countries: [Locale.Region]

  /// When the area came, or comes, into effect, if OpenAIP records it.
  public let activeFrom: Date?

  /// Free-text remarks, which state the rules that apply in the area.
  public let remarks: String?

  /// When the record was created.
  public let createdAt: Date?

  /// When the record was last changed.
  public let updatedAt: Date?

  /**
   Creates a record.

   - Parameters:
     - id: OpenAIP's identifier for the record.
     - name: The name.
     - type: The purpose of the area.
     - boundary: The area's boundary.
     - countries: The countries the area is in.
     - activeFrom: When the area came, or comes, into effect.
     - remarks: Free-text remarks, which state the rules that apply in the area.
     - createdAt: When the record was created.
     - updatedAt: When the record was last changed.
   */
  public init(
    id: String,
    name: String,
    type: SpecialRulesAreaType?,
    boundary: Polygon,
    countries: [Locale.Region] = [],
    activeFrom: Date? = nil,
    remarks: String? = nil,
    createdAt: Date? = nil,
    updatedAt: Date? = nil
  ) {
    self.id = id
    self.name = name
    self.type = type
    self.boundary = boundary
    self.countries = countries
    self.activeFrom = activeFrom
    self.remarks = remarks
    self.createdAt = createdAt
    self.updatedAt = updatedAt
  }
}
