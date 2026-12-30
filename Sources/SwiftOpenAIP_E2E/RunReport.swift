import Foundation
import SwiftOpenAIP

/**
 The machine-readable result of one end-to-end run, written with `--report`.

 The data watch workflow reads it to decide whether the exports parsed cleanly, and it
 becomes the baseline the next run is compared against.
 */
struct RunReport: Codable {

  /// Bumped when a field changes meaning, so a consumer can refuse a report it cannot read.
  static let currentSchemaVersion = 1

  let schemaVersion: Int

  /// The day the exports were downloaded, as `YYYY-MM-DD`.
  let date: String

  let finishedAt: Date

  /// Each export read, keyed by name, such as `ch_apt`.
  let sources: [String: SourceReport]

  /// Every record error, grouped so that the groups stay the same from day to day.
  let errorGroups: [ErrorGroup]

  /// The date of the report this run was compared against.
  let baselineDate: String?

  /// The error groups the baseline did not have, or every group when there was no baseline.
  let newErrorGroups: [ErrorGroup]

  /// Counts that moved more than their tolerance against the baseline, among the exports the
  /// run selected.
  let drift: [Drift]

  let failed: Bool
  let failureReasons: [String]

  init(
    date: String,
    sources: [String: SourceReport],
    errorGroups: [ErrorGroup],
    baseline: Self?,
    isSelected: (String) -> Bool
  ) {
    schemaVersion = Self.currentSchemaVersion
    self.date = date
    finishedAt = .now
    self.sources = sources
    self.errorGroups = errorGroups
    baselineDate = baseline?.date

    let knownKeys = Set(baseline?.errorGroups.map(\.key) ?? [])
    newErrorGroups = errorGroups.filter { !knownKeys.contains($0.key) }
    drift =
      baseline.map { Drift.between($0.sources.filter { isSelected($0.key) }, and: sources) }
      ?? []

    failureReasons = Self.failureReasons(
      sources: sources,
      newErrorGroups: newErrorGroups,
      hasBaseline: baseline != nil
    )
    failed = !failureReasons.isEmpty
  }

  /// Reads a report written by an earlier run.
  static func read(from url: URL) throws -> Self {
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    return try decoder.decode(Self.self, from: Data(contentsOf: url))
  }

  private static func failureReasons(
    sources: [String: SourceReport],
    newErrorGroups: [ErrorGroup],
    hasBaseline: Bool
  ) -> [String] {
    var reasons = sources.sorted { $0.key < $1.key }.compactMap { name, source in
      source.failure.map { "\(name): \($0)" }
        ?? (source.isEmpty ? "\(name): the export holds no records" : nil)
    }
    if !newErrorGroups.isEmpty {
      let count = newErrorGroups.count
      let groups = "\(count) record error group\(count == 1 ? "" : "s")"
      reasons.append(hasBaseline ? "\(groups) not seen in the baseline" : groups)
    }
    return reasons
  }

  /// Writes the report as JSON, creating missing intermediate directories.
  func write(to url: URL) throws {
    try FileManager.default.createDirectory(
      at: url.deletingLastPathComponent(),
      withIntermediateDirectories: true
    )
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    encoder.dateEncodingStrategy = .iso8601
    try encoder.encode(self).write(to: url)
  }
}

/// What one export held, or why it could not be read.
struct SourceReport: Codable {

  /// Where the export was downloaded from, for a listed export.
  let url: String?

  /// The file that was read.
  let file: String?

  /// The layer the export holds, as its filename suffix, such as `apt`.
  let layer: String?

  /// Why the export could not be downloaded or read.
  let failure: String?

  /// The counts that are not zero, keyed by ``Measure`` raw value.
  let counts: [String: Int]

  /// The number of record errors reported.
  let recordErrors: Int

  let durationSeconds: Double

  /// Whether the export was read but held no records.
  var isEmpty: Bool {
    failure == nil && Measure.records.allSatisfy { counts[$0.rawValue, default: 0] == 0 }
  }

  init(
    url: URL?,
    file: URL,
    layer: Layer?,
    dataset: OpenAIPDataset,
    recordErrors: Int,
    durationSeconds: Double
  ) {
    self.url = url?.absoluteString
    self.file = file.lastPathComponent
    self.layer = layer?.rawValue
    failure = nil
    counts = Dictionary(
      uniqueKeysWithValues: Measure.allCases.map { ($0.rawValue, $0.count(in: dataset)) }
    ).filter { $0.value > 0 }
    self.recordErrors = recordErrors
    self.durationSeconds = durationSeconds
  }

  init(url: URL?, file: URL?, layer: Layer?, failure: String) {
    self.url = url?.absoluteString
    self.file = file?.lastPathComponent
    self.layer = layer?.rawValue
    self.failure = failure
    counts = [:]
    recordErrors = 0
    durationSeconds = 0
  }
}

/**
 One kind of record error, with how often it occurred.

 Errors are grouped by kind, layer, field, and value. A value is part of the group only when
 it is an integer code, so that an unknown code forms a group of its own; other values differ
 from record to record, so they are kept as samples instead.
 */
struct ErrorGroup: Codable {

  /// How many sample records and values a group keeps.
  static let sampleLimit = 3

  let kind: Kind

  /// The layer of the records, as its filename suffix, such as `apt`.
  let layer: String
  let field: String?
  let value: String?
  var count: Int
  var sources: [String]
  var sampleRecords: [String]
  var sampleValues: [String]

  var key: Key { Key(kind: kind, layer: layer, field: field, value: value) }

  init(key: Key) {
    kind = key.kind
    layer = key.layer
    field = key.field
    value = key.value
    count = 0
    sources = []
    sampleRecords = []
    sampleValues = []
  }

  /// What went wrong with the records in a group.
  enum Kind: String, Codable, Comparable {
    case missingValue = "missing"
    case invalidValue = "invalid"
    case undecodable
    case other

    static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }
  }

  /// What the records in a group have in common.
  struct Key: Hashable, Comparable {
    let kind: Kind
    let layer: String
    let field: String?
    let value: String?

    static func < (lhs: Self, rhs: Self) -> Bool {
      (lhs.layer, lhs.field ?? "", lhs.kind, lhs.value ?? "")
        < (rhs.layer, rhs.field ?? "", rhs.kind, rhs.value ?? "")
    }
  }
}

/// A count that moved more than its tolerance between two runs.
struct Drift: Codable {

  /// The share of a count that may change between runs before it is reported.
  private static let tolerance = 0.10

  /// Counts smaller than this in the baseline move too much from run to run to judge.
  private static let minimumBaseline = 20

  let source: String
  let measure: String
  let was: Int

  /// The count in this run, or `nil` when the export was not read.
  let now: Int?

  let reason: String

  private init(source: String, measure: String, was: Int, now: Int?, reason: String) {
    self.source = source
    self.measure = measure
    self.was = was
    self.now = now
    self.reason = reason
  }

  /// Every count in `current` that moved beyond tolerance from `baseline`, and the records of every
  /// export the baseline read that `current` did not. Counts below the minimum are left out of
  /// both: OpenAIP publishes no export for a country without records, so deleting the last few
  /// records of a layer removes the export.
  static func between(
    _ baseline: [String: SourceReport],
    and current: [String: SourceReport]
  ) -> [Self] {
    baseline.sorted { $0.key < $1.key }.flatMap { name, was -> [Self] in
      guard let now = current[name], now.failure == nil else {
        return missingRecords(
          source: name,
          was: was,
          reason: current[name] == nil
            ? "The export is no longer listed." : "The export could not be read."
        )
      }
      return was.counts.sorted { $0.key < $1.key }.compactMap { measure, wasCount in
        drift(source: name, measure: measure, was: wasCount, now: now.counts[measure] ?? 0)
      }
    }
  }

  private static func missingRecords(source: String, was: SourceReport, reason: String) -> [Self] {
    Measure.records.compactMap { measure in
      guard let count = was.counts[measure.rawValue], count >= minimumBaseline else { return nil }
      return Self(source: source, measure: measure.rawValue, was: count, now: nil, reason: reason)
    }
  }

  private static func drift(source: String, measure: String, was: Int, now: Int) -> Self? {
    guard was >= minimumBaseline else { return nil }
    let change = Double(now - was) / Double(was)
    guard abs(change) > tolerance else { return nil }
    let percent = (abs(change) * 100).formatted(.number.precision(.fractionLength(1)))
    return Self(
      source: source,
      measure: measure,
      was: was,
      now: now,
      reason: "The count \(change < 0 ? "fell" : "rose") by \(percent)%."
    )
  }
}
