import Foundation
import SwiftOpenAIP

/// Prints the human-readable account of a run.
enum Summary {

  /// How many of a group's exports are named before the rest are counted.
  private static let namedSourceLimit = 5

  /// Prints what the exports of each layer held, and each export that could not be read.
  static func print(_ sources: [String: SourceReport]) {
    let byLayer = Dictionary(grouping: sources.values) { $0.layer ?? "" }
    for layer in Layer.allCases {
      guard let reports = byLayer[layer.rawValue] else { continue }
      Swift.print(describe(layer: layer, reports: reports))
    }
    for (name, source) in sources.sorted(by: { $0.key < $1.key }) {
      if let failure = source.failure {
        Swift.print("!! \(name): \(failure)")
      } else if source.isEmpty {
        Swift.print("!! \(name): no records")
      }
    }
  }

  /// Prints the record errors and the verdict.
  static func print(_ report: RunReport) {
    print(report.errorGroups, newGroups: report.baselineDate.map { _ in report.newErrorGroups })
    for drift in report.drift {
      Swift.print(
        "drift: \(drift.source) \(drift.measure) \(drift.was) → \(drift.now.map(String.init) ?? "missing"): \(drift.reason)"
      )
    }
    Swift.print(report.failed ? "FAILED: \(report.failureReasons.joined(separator: "; "))" : "OK")
  }

  /// Prints record error groups, marking those in `newGroups` when it is given.
  static func print(_ groups: [ErrorGroup], newGroups: [ErrorGroup]?) {
    Swift.print("== record errors")
    if groups.isEmpty { Swift.print("none") }
    let newKeys = Set((newGroups ?? []).map(\.key))
    for group in groups {
      Swift.print("\(newKeys.contains(group.key) ? "NEW " : "")\(describe(group))")
    }
  }

  private static func describe(layer: Layer, reports: [SourceReport]) -> String {
    func total(_ measure: Measure) -> Int {
      reports.reduce(0) { $0 + $1.counts[measure.rawValue, default: 0] }
    }
    let details: [Measure] =
      switch layer {
        case .airports: [.airports, .runways, .runwayThresholds, .airportFrequencies]
        case .airspaces: [.airspaces, .airspaceFrequencies]
        case .navaids: [.navaids]
        case .reportingPoints: [.reportingPoints]
        case .obstacles: [.obstacles]
        case .hotspots: [.hotspots]
        case .hangGlidingSites: [.hangGlidingSites]
        case .RCAirfields: [.RCAirfields]
        case .RCAirfieldAirspaces: [.RCAirfieldAirspaces]
        case .specialRulesAreas: [.specialRulesAreas]
        case .specialRulesAreaAirspaces: [.specialRulesAreaAirspaces]
      }
    let counts = details.map { "\($0.rawValue): \(total($0))" }.joined(separator: ", ")
    let errors = reports.reduce(0) { $0 + $1.recordErrors }
    let seconds = reports.reduce(0) { $0 + $1.durationSeconds }
      .formatted(.number.precision(.fractionLength(1)))
    return
      "== \(layer.rawValue): \(reports.count) files, \(counts), record errors: \(errors) (\(seconds) s)"
  }

  private static func describe(_ group: ErrorGroup) -> String {
    let field = group.field.map { ".\($0)" } ?? ""
    let value = group.value.map { " = \($0)" } ?? ""
    let samples =
      group.sampleValues.isEmpty ? "" : " e.g. \(group.sampleValues.joined(separator: ", "))"
    let named = group.sources.prefix(namedSourceLimit).joined(separator: ", ")
    let others = group.sources.count - namedSourceLimit
    let sources = others > 0 ? "\(named) and \(others) more" : named
    return
      "\(group.kind.rawValue) \(group.layer)\(field)\(value) ×\(group.count)\(samples) [\(sources)]"
  }
}
