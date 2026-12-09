import Foundation
import SwiftOpenAIP

/// Groups the record errors a run reports, by what they have in common.
final class ErrorCollector {
  private var groupsByKey = [ErrorGroup.Key: ErrorGroup]()

  /// Every group, in a stable order.
  var groups: [ErrorGroup] {
    groupsByKey.sorted { $0.key < $1.key }.map(\.value)
  }

  /**
   The group an error belongs in, the record it names, and a value to keep as a sample.

   An integer is an OpenAIP code, so it is part of the group; any other value differs from
   record to record and is kept as a sample.
   */
  private static func classify(
    _ error: any Error
  ) -> (key: ErrorGroup.Key, record: String, sample: String?) {
    switch error as? OpenAIPRecordError {
      case let .missingValue(layer, id, field):
        return (
          .init(kind: .missingValue, layer: layer.rawValue, field: field, value: nil), id, nil
        )
      case let .invalidValue(layer, id, field, value):
        let isCode = Int(value) != nil
        return (
          .init(
            kind: .invalidValue,
            layer: layer.rawValue,
            field: field,
            value: isCode ? value : nil
          ),
          id,
          isCode ? nil : value
        )
      case let .undecodable(layer, index, reason):
        return (
          .init(kind: .undecodable, layer: layer.rawValue, field: nil, value: nil),
          "#\(index)",
          reason
        )
      case nil:
        let type = String(describing: type(of: error))
        return (
          .init(kind: .other, layer: type, field: nil, value: error.localizedDescription),
          "",
          nil
        )
    }
  }

  private static func append(_ sample: String, to samples: inout [String]) {
    guard samples.count < ErrorGroup.sampleLimit, !samples.contains(sample) else { return }
    samples.append(sample)
  }

  /// Records an error reported while reading the named source.
  func record(_ error: any Error, source: String) {
    let (key, record, sample) = Self.classify(error)
    var group = groupsByKey[key] ?? ErrorGroup(key: key)
    group.count += 1
    if !group.sources.contains(source) { group.sources.append(source) }
    Self.append(record, to: &group.sampleRecords)
    if let sample { Self.append(sample, to: &group.sampleValues) }
    groupsByKey[key] = group
  }
}
