import Foundation

/**
 How a record type is read from JSON: the shape it is decoded into, and how that shape is
 turned into the record.

 Every ``OpenAIPRecord`` conforms. The conformance is internal, so the public protocol carries
 no parsing requirements beyond its ``OpenAIPRecord/parser``.
 */
protocol RecordParsing: OpenAIPRecord {

  /// The record's JSON object, with every field optional and codes left as integers.
  associatedtype Raw: Decodable

  /**
   Builds a record from its decoded JSON.

   - Parameters:
     - raw: The record's decoded JSON.
     - context: The record's identifier and layer, and the means to report problems.
   - Returns: The record, or `nil` if a required value is missing or invalid. The problem is
     reported through `context` either way.
   */
  static func build(_ raw: Raw, context: RecordContext) -> Self?
}
