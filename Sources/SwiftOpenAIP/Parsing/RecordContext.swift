import Foundation

/**
 The record being built, and the means to report problems with it.

 Fields are named by their JSON path from the record, without array indexes, such as
 `runways.surface.mainComposite`.
 */
struct RecordContext {

  /// The layer the record belongs to.
  let layer: Layer

  /// The record's `_id`.
  let id: String

  /// Receives problems with the record.
  let report: (any Error) -> Void

  /// Reports that a required value is missing.
  func missing(_ field: String) {
    report(OpenAIPRecordError.missingValue(layer: layer, id: id, field: field))
  }

  /// Reports that a value could not be parsed or is a code its list does not contain.
  func invalid(_ field: String, value: some CustomStringConvertible) {
    report(
      OpenAIPRecordError.invalidValue(layer: layer, id: id, field: field, value: value.description)
    )
  }

  /// The value, or `nil` (with the problem reported) if it is missing.
  func required<T>(_ value: T?, field: String) -> T? {
    if value == nil { missing(field) }
    return value
  }

  /// A coded value, or `nil` (with the problem reported) if `parse` rejects it. A missing
  /// value is `nil` without a report.
  func code<Value: CustomStringConvertible, T>(
    _ value: Value?,
    field: String,
    parse: (Value) -> T?
  ) -> T? {
    guard let value else { return nil }
    guard let parsed = parse(value) else {
      invalid(field, value: value)
      return nil
    }
    return parsed
  }

  /// An enum case by its raw value, or `nil` (with the problem reported) if no case has it.
  /// A missing value is `nil` without a report.
  func code<T: RawRepresentable>(_ value: T.RawValue?, field: String) -> T?
  where T.RawValue: CustomStringConvertible {
    code(value, field: field, parse: T.init(rawValue:))
  }

  /// The enum cases for a list of raw values, reporting and omitting values no case has.
  func codes<T: RawRepresentable>(_ values: [T.RawValue]?, field: String) -> [T]
  where T.RawValue: CustomStringConvertible {
    (values ?? []).compactMap { code($0, field: field) }
  }

  /// The set of enum cases for a list of raw values, reporting and omitting values no case
  /// has.
  func codeSet<T: RawRepresentable & Hashable>(_ values: [T.RawValue]?, field: String) -> Set<T>
  where T.RawValue: CustomStringConvertible {
    Set(codes(values, field: field))
  }
}
