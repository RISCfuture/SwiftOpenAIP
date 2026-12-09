import Foundation

@testable import SwiftOpenAIP

/// Export files trimmed from real OpenAIP data, kept in the test bundle, and helpers for
/// reading JSON written in a test.
enum Fixtures {

  static func url(_ name: String) throws -> URL {
    guard
      let url = Bundle.module.url(forResource: name, withExtension: nil, subdirectory: "Fixtures")
    else {
      throw FixtureError.missing(name)
    }
    return url
  }

  /// Reads a fixture export file, collecting the record errors it reports.
  static func records<Record: OpenAIPRecord>(
    _: Record.Type,
    fixture name: String
  ) throws -> (records: [Record], problems: [RecordProblem]) {
    var problems = [RecordProblem]()
    let records = try Record.records(from: url(name)) { problems.append(RecordProblem($0)) }
    return (records, problems)
  }

  /// Reads records from JSON written in a test, collecting the record errors it reports.
  static func records<Record: OpenAIPRecord>(
    _: Record.Type,
    json: String
  ) throws -> (records: [Record], problems: [RecordProblem]) {
    var problems = [RecordProblem]()
    let records = try Record.records(from: Data(json.utf8)) { problems.append(RecordProblem($0)) }
    return (records, problems)
  }

  /// Reads a single record from JSON written in a test, collecting the record errors it
  /// reports.
  static func record<Record: OpenAIPRecord>(
    _ type: Record.Type,
    json: String
  ) throws -> (record: Record?, problems: [RecordProblem]) {
    let (records, problems) = try records(type, json: "[\(json)]")
    return (records.only, problems)
  }

  /// Decodes one of the shared raw JSON shapes, such as ``RawVerticalLimit``, from JSON
  /// written in a test.
  static func raw<Raw: Decodable>(_ type: Raw.Type, json: String) throws -> Raw {
    try JSONDecoder.openAIP.decode(type, from: Data(json.utf8))
  }

  /**
   Runs `body` with the context of a record being built, collecting the problems it reports.

   - Parameters:
     - layer: The record's layer.
     - id: The record's identifier.
     - body: Builds a value with the context.
   */
  static func building<T>(
    layer: Layer = .airspaces,
    id: String = "rec",
    _ body: (RecordContext) -> T
  ) -> (value: T, problems: [RecordProblem]) {
    var problems = [RecordProblem]()
    let context = RecordContext(layer: layer, id: id) { problems.append(RecordProblem($0)) }
    let value = body(context)
    return (value, problems)
  }

  enum FixtureError: Error {
    case missing(String)
  }
}

/// A record error reported through the error callback, in a form tests can compare.
enum RecordProblem: Equatable, CustomStringConvertible {
  case missing(layer: Layer, id: String, field: String)
  case invalid(layer: Layer, id: String, field: String, value: String)
  case undecodable(layer: Layer, index: Int)
  case unexpected(String)

  var description: String {
    switch self {
      case let .missing(layer, id, field): "\(layer) \(id) has no \(field)"
      case let .invalid(layer, id, field, value): "\(layer) \(id) has \(field) = \(value)"
      case let .undecodable(layer, index): "\(layer) [\(index)] is undecodable"
      case .unexpected(let error): error
    }
  }

  /// The field the problem is with, if it is with a field.
  var field: String? {
    switch self {
      case .missing(_, _, let field), .invalid(_, _, let field, _): field
      case .undecodable, .unexpected: nil
    }
  }

  init(_ error: any Error) {
    switch error as? OpenAIPRecordError {
      case let .missingValue(layer, id, field):
        self = .missing(layer: layer, id: id, field: field)
      case let .invalidValue(layer, id, field, value):
        self = .invalid(layer: layer, id: id, field: field, value: value)
      case let .undecodable(layer, index, _):
        self = .undecodable(layer: layer, index: index)
      case nil:
        self = .unexpected(String(describing: error))
    }
  }
}

extension Collection {
  /// The collection's single element, or `nil` if it has none or several.
  var only: Element? { count == 1 ? first : nil }
}
