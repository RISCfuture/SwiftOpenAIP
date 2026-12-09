public import Foundation

/// A take-off or landing site for hang gliders and paragliders.
public struct HangGlidingSite: OpenAIPRecord {

  /// The filter that narrows a Core API query for records of this type.
  public typealias Filter = HangGlidingSiteFilter

  /// ``Layer/hangGlidingSites``.
  public static let layer = Layer.hangGlidingSites

  /// Reads hang gliding sites from JSON.
  public static let parser = RecordParser<Self>()

  /// OpenAIP's identifier for the record.
  public let id: String

  /// The name.
  public let name: String

  /// Whether pilots take off from or land at the site.
  public let type: HangGlidingSiteType?

  /// The kinds of aircraft the site is suitable for. Empty if OpenAIP doesn't say.
  public let categories: Set<Category>

  /// The ways to reach the site. Empty if OpenAIP doesn't say.
  public let access: Set<Access>

  /// Whether the site is certified.
  public let isCertified: Bool?

  /// The wind directions the site is suitable for. Other directions are unfavorable or
  /// dangerous. Empty if OpenAIP doesn't say.
  public let suitableWindDirections: Set<CompassPoint>

  /// The site's countries.
  public let countries: [Locale.Region]

  /// The site's position, with its elevation.
  public let location: Location

  /// The height of the geoid above the reference ellipsoid at the site.
  public let geoidHeight: Measurement<UnitLength>?

  /// Photos and charts of the site.
  public let images: [Image]

  /// Free-form remarks.
  public let remarks: String?

  /// When OpenAIP created the record.
  public let createdAt: Date?

  /// When OpenAIP last changed the record.
  public let updatedAt: Date?

  /**
   Creates a record.

   - Parameters:
     - id: OpenAIP's identifier for the record.
     - name: The name.
     - type: Whether pilots take off from or land at the site.
     - categories: The kinds of aircraft the site is suitable for.
     - access: The ways to reach the site.
     - isCertified: Whether the site is certified.
     - suitableWindDirections: The wind directions the site is suitable for.
     - countries: The site's countries.
     - location: The site's position, with its elevation.
     - geoidHeight: The height of the geoid above the reference ellipsoid at the site.
     - images: Photos and charts of the site.
     - remarks: Free-form remarks.
     - createdAt: When OpenAIP created the record.
     - updatedAt: When OpenAIP last changed the record.
   */
  public init(
    id: String,
    name: String,
    type: HangGlidingSiteType? = nil,
    categories: Set<Category> = [],
    access: Set<Access> = [],
    isCertified: Bool? = nil,
    suitableWindDirections: Set<CompassPoint> = [],
    countries: [Locale.Region] = [],
    location: Location,
    geoidHeight: Measurement<UnitLength>? = nil,
    images: [Image] = [],
    remarks: String? = nil,
    createdAt: Date? = nil,
    updatedAt: Date? = nil
  ) {
    self.id = id
    self.name = name
    self.type = type
    self.categories = categories
    self.access = access
    self.isCertified = isCertified
    self.suitableWindDirections = suitableWindDirections
    self.countries = countries
    self.location = location
    self.geoidHeight = geoidHeight
    self.images = images
    self.remarks = remarks
    self.createdAt = createdAt
    self.updatedAt = updatedAt
  }
}

extension HangGlidingSite {

  /// A kind of aircraft a site is suitable for.
  public enum Category: Int, Sendable, Codable, CaseIterable {

    /// Paragliders.
    case paraglider = 0

    /// Fixed-wing hang gliders.
    case fixedWing = 1
  }

  /// A way to reach a site.
  public enum Access: Int, Sendable, Codable, CaseIterable {

    /// On foot.
    case hike = 0

    /// By cable car.
    case cableCar = 1

    /// By chair lift.
    case chairLift = 2

    /// By car.
    case car = 3

    /// By shuttle or bus.
    case shuttleBus = 4
  }
}
