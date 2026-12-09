import SwiftOpenAIP

/// Tallies how records read from the Core API compare with the same records in an export.
struct ExportComparison<R: OpenAIPRecord>: CustomStringConvertible {

  /// Properties in which a record may differ from the export because some exports simplify
  /// boundaries, giving them fewer points.
  private static var simplifiedProperties: Set<String> { ["boundary"] }

  /// The property that differs when a record was edited after the export was made.
  private static var editTimeProperty: String { "updatedAt" }

  private let exported: [String: R]
  private var matching = 0
  private var missing = 0
  private var edited = 0
  private var simplified = 0

  /// The records that differ from the export for no known reason, with the properties that
  /// differ.
  private(set) var unexplained = [(id: String, properties: [String])]()

  var description: String {
    [
      "\(matching) match",
      "\(edited) edited since",
      "\(simplified) with a simplified boundary",
      "\(missing) not in it",
      "\(unexplained.count) unexplained"
    ]
    .joined(separator: ", ")
  }

  init(exported: [R]) {
    self.exported = Dictionary(exported.map { ($0.id, $0) }) { first, _ in first }
  }

  /// Compares a record with the export's record of the same identifier.
  mutating func add(_ record: R) {
    guard let exportedRecord = exported[record.id] else {
      missing += 1
      return
    }
    let properties = RecordComparison.differingProperties(record, exportedRecord)
    if properties.isEmpty {
      matching += 1
    } else if properties.contains(Self.editTimeProperty) {
      edited += 1
    } else if Self.simplifiedProperties.isSuperset(of: properties) {
      simplified += 1
    } else {
      unexplained.append((record.id, properties))
    }
  }
}
