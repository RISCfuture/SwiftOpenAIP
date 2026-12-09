import Foundation

/**
 A set of OpenAIP records published in its own export file for each country.

 The raw value is the layer's suffix in export filenames: `us_apt.json` holds the airports
 of the United States.
 */
public enum Layer: String, Sendable, Codable, CaseIterable {

  /// ``Airport`` records.
  case airports = "apt"

  /// ``Airspace`` records.
  case airspaces = "asp"

  /// ``Navaid`` records.
  case navaids = "nav"

  /// ``ReportingPoint`` records.
  case reportingPoints = "rpp"

  /// ``Obstacle`` records.
  case obstacles = "obs"

  /// ``Hotspot`` records.
  case hotspots = "hot"

  /// ``HangGlidingSite`` records.
  case hangGlidingSites = "hgl"

  /// ``RCAirfield`` records.
  case RCAirfields = "rca"

  /// ``Airspace`` records for the airspace around RC airfields.
  case RCAirfieldAirspaces = "raa"

  /// ``SpecialRulesArea`` records.
  case specialRulesAreas = "sra"

  /// ``Airspace`` records for special rules areas.
  case specialRulesAreaAirspaces = "sraa"

  private static let exportExtension = ".json"

  /// The singular name of the layer's records, for error messages.
  var recordName: String {
    switch self {
      case .airports: String(localized: "Airport", bundle: .module)
      case .airspaces: String(localized: "Airspace", bundle: .module)
      case .navaids: String(localized: "Navaid", bundle: .module)
      case .reportingPoints: String(localized: "Reporting point", bundle: .module)
      case .obstacles: String(localized: "Obstacle", bundle: .module)
      case .hotspots: String(localized: "Hotspot", bundle: .module)
      case .hangGlidingSites: String(localized: "Hang gliding site", bundle: .module)
      case .RCAirfields: String(localized: "RC airfield", bundle: .module)
      case .RCAirfieldAirspaces: String(localized: "RC airfield airspace", bundle: .module)
      case .specialRulesAreas: String(localized: "Special rules area", bundle: .module)
      case .specialRulesAreaAirspaces:
        String(localized: "Special rules area airspace", bundle: .module)
    }
  }

  /**
   The layer of an export file named `{country}_{layer}.json`, such as `ch_apt.json`.

   - Parameter filename: The export file's name, without its directory.
   */
  init?(exportFilename filename: String) {
    guard filename.hasSuffix(Self.exportExtension),
      let separator = filename.lastIndex(of: "_")
    else { return nil }
    let suffix = filename[filename.index(after: separator)...].dropLast(Self.exportExtension.count)
    self.init(rawValue: String(suffix))
  }
}
