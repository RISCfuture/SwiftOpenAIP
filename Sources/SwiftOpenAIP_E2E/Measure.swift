import SwiftOpenAIP

/// A count the report records for each export, so that a day on which records quietly go
/// missing shows up against the run before.
enum Measure: String, CaseIterable {
  case airports
  case runways
  case runwayThresholds
  case airportFrequencies
  case airspaces
  case airspaceFrequencies
  case navaids
  case reportingPoints
  case obstacles
  case hotspots
  case hangGlidingSites
  case RCAirfields
  case RCAirfieldAirspaces
  case specialRulesAreas
  case specialRulesAreaAirspaces

  /// The measures that count an export's records, one per layer.
  static let records: [Self] = [
    .airports, .airspaces, .navaids, .reportingPoints, .obstacles, .hotspots,
    .hangGlidingSites, .RCAirfields, .RCAirfieldAirspaces, .specialRulesAreas,
    .specialRulesAreaAirspaces
  ]

  /// The count of this measure in a data set.
  func count(in dataset: OpenAIPDataset) -> Int {
    let runways = dataset.airports.flatMap(\.runways)
    switch self {
      case .airports: return dataset.airports.count
      case .runways: return runways.count
      case .runwayThresholds: return runways.count { $0.threshold != nil }
      case .airportFrequencies: return dataset.airports.flatMap(\.frequencies).count
      case .airspaces: return dataset.airspaces.count
      case .airspaceFrequencies: return dataset.airspaces.flatMap(\.frequencies).count
      case .navaids: return dataset.navaids.count
      case .reportingPoints: return dataset.reportingPoints.count
      case .obstacles: return dataset.obstacles.count
      case .hotspots: return dataset.hotspots.count
      case .hangGlidingSites: return dataset.hangGlidingSites.count
      case .RCAirfields: return dataset.RCAirfields.count
      case .RCAirfieldAirspaces: return dataset.RCAirfieldAirspaces.count
      case .specialRulesAreas: return dataset.specialRulesAreas.count
      case .specialRulesAreaAirspaces: return dataset.specialRulesAreaAirspaces.count
    }
  }
}
