import Foundation
import SwiftOpenAIP

/// Checks the Core API against the exports: for each layer it fetches a page of one country's
/// records, fetches the first of them again by its identifier, and compares the page with the
/// export.
struct APISmokeTest {
  private static let sampleSize: UInt = 100

  let client: CoreAPIClient
  let exports = ExportDownloader()
  let country: Locale.Region
  let layers: [Layer]

  /// Runs the checks, printing each outcome, and returns the reasons the run failed.
  func run(collector: ErrorCollector) async -> [String] {
    var failures = [String]()
    for layer in layers {
      failures += await check(layer, collector: collector).map { "\(layer.rawValue): \($0)" }
    }
    return failures
  }

  private func check(_ layer: Layer, collector: ErrorCollector) async -> [String] {
    let common = CommonFilter(country: country)
    let report = { (error: any Error) in collector.record(error, source: "api/\(layer.rawValue)") }
    return switch layer {
      case .airports:
        await check(Airport.self, filter: AirportFilter(common: common), report: report)
      case .airspaces:
        await check(Airspace.self, filter: AirspaceFilter(common: common), report: report)
      case .navaids:
        await check(Navaid.self, filter: NavaidFilter(common: common), report: report)
      case .reportingPoints:
        await check(
          ReportingPoint.self,
          filter: ReportingPointFilter(common: common),
          report: report
        )
      case .obstacles:
        await check(Obstacle.self, filter: ObstacleFilter(common: common), report: report)
      case .hotspots:
        await check(Hotspot.self, filter: HotspotFilter(common: common), report: report)
      case .hangGlidingSites:
        await check(
          HangGlidingSite.self,
          filter: HangGlidingSiteFilter(common: common),
          report: report
        )
      case .RCAirfields:
        await check(RCAirfield.self, filter: RCAirfieldFilter(common: common), report: report)
      case .RCAirfieldAirspaces:
        await checkRCAirfieldAirspaces(report: report)
      case .specialRulesAreas:
        await check(
          SpecialRulesArea.self,
          filter: SpecialRulesAreaFilter(common: common),
          report: report
        )
      case .specialRulesAreaAirspaces:
        await checkSpecialRulesAreaAirspaces(report: report)
    }
  }

  private func checkRCAirfieldAirspaces(report: @escaping (any Error) -> Void) async -> [String] {
    await checkAirspaceList(
      .RCAirfieldAirspaces,
      fetch: {
        try await client.RCAirfieldAirspaces(
          filter: RCAirfieldAirspaceFilter(country: country),
          errorCallback: report
        )
      },
      export: { try await exports.RCAirfieldAirspaces(country: country, errorCallback: report) }
    )
  }

  private func checkSpecialRulesAreaAirspaces(
    report: @escaping (any Error) -> Void
  ) async -> [String] {
    await checkAirspaceList(
      .specialRulesAreaAirspaces,
      fetch: {
        try await client.specialRulesAreaAirspaces(
          filter: SpecialRulesAreaAirspaceFilter(country: country),
          errorCallback: report
        )
      },
      export: {
        try await exports.specialRulesAreaAirspaces(country: country, errorCallback: report)
      }
    )
  }

  /// Fetches a layer the API serves only as a whole list of airspaces, and counts it against
  /// the export. Their identifiers differ from the export's, so they can't be compared one by
  /// one. A country with none has no export to count against.
  private func checkAirspaceList(
    _ layer: Layer,
    fetch: () async throws -> [Airspace],
    export: () async throws -> [Airspace]
  ) async -> [String] {
    let name = "== api \(layer.rawValue)"
    do {
      let airspaces = try await fetch()
      guard !airspaces.isEmpty else {
        print("\(name): no records in \(country.identifier)")
        return []
      }
      let exported = try await export()
      print(
        "\(name): \(airspaces.count) records in \(country.identifier); the export has \(exported.count)"
      )
      return []
    } catch OpenAIPError.pagingUnsupported(_, let totalCount) {
      print(
        "\(name): \(totalCount) records in \(country.identifier), more than the API returns at once; not compared"
      )
      return []
    } catch {
      return [SwiftOpenAIP_E2E.describe(error)]
    }
  }

  private func check<R: OpenAIPRecord>(
    _ type: R.Type,
    filter: R.Filter,
    report: @escaping (any Error) -> Void
  ) async -> [String] {
    let name = "== api \(R.layer.rawValue)"
    do {
      let page = try await client.page(
        type,
        filter: filter,
        limit: Self.sampleSize,
        errorCallback: report
      )
      guard let first = page.items.first else {
        print("\(name): no records in \(country.identifier)")
        return []
      }
      print(
        "\(name): \(page.totalCount) records in \(page.totalPages) pages; comparing \(page.items.count)"
      )
      return try await compareWithSingleRecord(first, report: report)
        + compareWithExport(page.items, report: report)
    } catch {
      return [SwiftOpenAIP_E2E.describe(error)]
    }
  }

  /// Fetches a listed record again by its identifier, which must give the same record.
  private func compareWithSingleRecord<R: OpenAIPRecord>(
    _ record: R,
    report: @escaping (any Error) -> Void
  ) async throws(OpenAIPError) -> [String] {
    guard let fetched = try await client.record(R.self, id: record.id, errorCallback: report) else {
      return ["\(record.id) could not be read when fetched by its identifier"]
    }
    guard fetched != record else { return [] }
    let properties = RecordComparison.differingProperties(record, fetched)
    return [
      "\(record.id) differs between the list and the single-record response in \(properties.joined(separator: ", "))"
    ]
  }

  /// Prints how the records compare with the export's, and returns a failure for each that
  /// differs in a way neither an edit since the export nor the export's simplification
  /// explains.
  private func compareWithExport<R: OpenAIPRecord>(
    _ records: [R],
    report: @escaping (any Error) -> Void
  ) async throws(OpenAIPError) -> [String] {
    let exported = try await exports.records(R.self, country: country, errorCallback: report)
    var tally = ExportComparison(exported: exported)
    for record in records { tally.add(record) }
    print("   export: \(tally)")
    return tally.unexplained.map { id, properties in
      "\(id) differs from the export in \(properties.joined(separator: ", "))"
    }
  }
}
