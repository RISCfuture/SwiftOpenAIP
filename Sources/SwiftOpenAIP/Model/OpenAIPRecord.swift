public import Foundation

/**
 A record from one of OpenAIP's layers, such as an ``Airport`` or an ``Airspace``.

 Every record carries OpenAIP's identifier for it, which is stable across exports and is the
 key the Core API looks records up by.

 Only SwiftOpenAIP's record types can conform, because only SwiftOpenAIP can create their
 ``parser``.
 */
public protocol OpenAIPRecord: Sendable, Codable, Hashable, Identifiable where ID == String {

  /// The filter that narrows a Core API query for records of this type.
  associatedtype Filter: RecordFilter

  /// The layer whose export files and API endpoint hold records of this type.
  static var layer: Layer { get }

  /// Reads records of this type from JSON.
  static var parser: RecordParser<Self> { get }
}

extension OpenAIPRecord {

  /**
   Reads records of this type from an export file or a Core API response.

   - Parameters:
     - data: A JSON array of records, as in an export file, or a page of records, as the
       Core API returns.
     - errorCallback: Called for each record that can't be read in full. The record is
       skipped or the affected value omitted, and reading continues.
   - Returns: The records that could be read.
   - Throws: ``OpenAIPError/malformedJSON(reason:)`` if the data isn't a JSON array or page
     of records.
   */
  public static func records(
    from data: Data,
    errorCallback: ((any Error) -> Void)? = nil
  ) throws(OpenAIPError) -> [Self] {
    try page(from: data, allowingArray: true, errorCallback: errorCallback).items
  }

  /**
   Reads records of this type from an export file.

   - Parameters:
     - url: The export file, such as `ch_apt.json`.
     - errorCallback: Called for each record that can't be read in full. The record is
       skipped or the affected value omitted, and reading continues.
   - Returns: The records that could be read.
   - Throws: ``OpenAIPError/fileNotFound(_:)`` if the file can't be read, or
     ``OpenAIPError/malformedJSON(reason:)`` if it isn't a JSON array or page of records.
   */
  public static func records(
    from url: URL,
    errorCallback: ((any Error) -> Void)? = nil
  ) throws(OpenAIPError) -> [Self] {
    try records(from: RecordFile.contents(of: url), errorCallback: errorCallback)
  }

  /**
   Reads a page of records from a Core API list response.

   - Parameters:
     - data: The response body: a page envelope, or, if `allowingArray` is set, a bare array.
     - allowingArray: Whether a bare JSON array is accepted, as a single page holding every
       record.
     - layer: The layer problems are reported as belonging to.
     - errorCallback: Called for each record that can't be read in full.
   - Throws: ``OpenAIPError/malformedJSON(reason:)`` if the data isn't a page of records.
   */
  static func page(
    from data: Data,
    allowingArray: Bool = false,
    layer: Layer = layer,
    errorCallback: ((any Error) -> Void)?
  ) throws(OpenAIPError) -> Page<Self> {
    try parser.decodePage(data, allowingArray, layer, errorCallback ?? { _ in })
  }

  /**
   Reads a single record from a Core API response for one record.

   - Parameters:
     - data: The response body: a single JSON record.
     - errorCallback: Called if the record can't be read in full.
   - Returns: The record, or `nil` if it can't be read; the reason is passed to
     `errorCallback`.
   - Throws: ``OpenAIPError/malformedJSON(reason:)`` if the data isn't JSON.
   */
  static func record(
    from data: Data,
    errorCallback: ((any Error) -> Void)?
  ) throws(OpenAIPError) -> Self? {
    try parser.decodeRecord(data, layer, errorCallback ?? { _ in })
  }
}
