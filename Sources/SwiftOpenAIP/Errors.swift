public import Foundation

/// Errors that stop OpenAIP data from being read or fetched at all.
public enum OpenAIPError: Error, LocalizedError, Sendable {

  /// The file does not exist or could not be read.
  case fileNotFound(URL)

  /**
   The data is not JSON, or is not an array or page of records.

   - Parameter reason: Where and why decoding failed.
   */
  case malformedJSON(reason: String)

  /**
   The layer of an export file could not be told from its name, which should end in a layer
   suffix such as `_apt.json`.

   - Parameter filename: The file's name.
   */
  case unknownLayer(filename: String)

  /**
   A server responded with an HTTP error status.

   - Parameters:
     - status: The HTTP status code.
     - url: The URL requested.
   */
  case HTTPError(status: Int, url: URL)

  /**
   The Core API rejected a request, explaining why.

   - Parameters:
     - status: The HTTP status code.
     - code: The API's error code.
     - message: The API's description of the error.
   */
  case APIError(status: Int, code: String, message: String)

  /**
   The Core API matched more records than one response holds, but can't be paged through: it
   returned a page other than the one asked for, or named a next page that doesn't follow it.

   - Parameters:
     - url: The URL requested.
     - totalCount: How many records the query matched.
   */
  case pagingUnsupported(url: URL, totalCount: UInt)

  /**
   The export bucket's file listing could not be read.

   - Parameter reason: Why the listing could not be read.
   */
  case exportListingUnreadable(reason: String)

  /**
   A request could not be completed, because the server could not be reached or the
   connection failed.

   - Parameters:
     - url: The URL requested.
     - reason: The networking system's description of the failure.
   */
  case connectionFailed(url: URL, reason: String)

  /// A general description of the error: whether data could not be read, or could not be
  /// fetched.
  public var errorDescription: String? {
    switch self {
      case .fileNotFound:
        String(localized: "OpenAIP file was not found.", bundle: .module)
      case .malformedJSON, .unknownLayer:
        String(localized: "OpenAIP data could not be read.", bundle: .module)
      case .HTTPError, .APIError, .pagingUnsupported, .exportListingUnreadable, .connectionFailed:
        String(localized: "OpenAIP data could not be downloaded.", bundle: .module)
    }
  }

  /// The specific problem: the file, response, or listing at fault, and why.
  public var failureReason: String? {
    switch self {
      case .fileNotFound(let url):
        String(
          localized: "No file could be read at “\(url.path(percentEncoded: false))”.",
          bundle: .module
        )
      case .malformedJSON(let reason):
        String(localized: "The JSON could not be decoded: \(reason)", bundle: .module)
      case .unknownLayer(let filename):
        String(
          localized:
            "“\(filename)” is not named like an export of a layer SwiftOpenAIP reads, such as “ch_apt.json”.",
          bundle: .module
        )
      case let .HTTPError(status, url):
        String(
          localized: "Received HTTP status \(String(status)) from “\(url.absoluteString)”.",
          bundle: .module
        )
      case let .APIError(status, code, message):
        String(
          localized:
            "The OpenAIP API returned HTTP status \(String(status)), error \(code): \(message)",
          bundle: .module
        )
      case let .pagingUnsupported(url, totalCount):
        String(
          localized:
            "“\(url.absoluteString)” matched \(String(totalCount)) records, more than it returns at once, and can’t be paged through.",
          bundle: .module
        )
      case .exportListingUnreadable(let reason):
        String(localized: "The list of export files could not be read: \(reason)", bundle: .module)
      case let .connectionFailed(url, reason):
        String(
          localized: "Could not connect to “\(url.absoluteString)”: \(reason)",
          bundle: .module
        )
    }
  }

  /// How to avoid the error, where a different request would.
  public var recoverySuggestion: String? {
    switch self {
      case .pagingUnsupported:
        String(localized: "Narrow the query, for example to one country.", bundle: .module)
      default: nil
    }
  }
}

/// Problems with a single record. The record is skipped, or the affected value omitted,
/// and the rest of the data is still read.
public enum OpenAIPRecordError: Error, LocalizedError, Sendable {

  /**
   A required value is missing.

   - Parameters:
     - layer: The layer the record belongs to.
     - id: The record's OpenAIP identifier.
     - field: The JSON path of the missing value, from the record, such as
       `runways.designator`.
   */
  case missingValue(layer: Layer, id: String, field: String)

  /**
   A value could not be parsed, or is a code its code list does not contain.

   - Parameters:
     - layer: The layer the record belongs to.
     - id: The record's OpenAIP identifier.
     - field: The JSON path of the value, from the record, such as `runways.surface.mainComposite`.
     - value: The value as written in the data.
   */
  case invalidValue(layer: Layer, id: String, field: String, value: String)

  /**
   An element of a record array could not be decoded, or has no identifier.

   - Parameters:
     - layer: The layer being read.
     - index: The element's position in the array or page, counting from 0.
     - reason: Where and why decoding failed.
   */
  case undecodable(layer: Layer, index: Int, reason: String)

  /// A general description of the error, the same for every record error.
  public var errorDescription: String? {
    String(localized: "An OpenAIP record could not be read.", bundle: .module)
  }

  /// The specific problem, naming the record and the field or value at fault.
  public var failureReason: String? {
    switch self {
      case let .missingValue(layer, id, field):
        String(localized: "\(layer.recordName) “\(id)” has no \(field).", bundle: .module)
      case let .invalidValue(layer, id, field, value):
        String(
          localized: "\(layer.recordName) “\(id)” has an invalid \(field): “\(value)”.",
          bundle: .module
        )
      case let .undecodable(layer, index, reason):
        String(
          localized: "\(layer.recordName) record \(String(index)) could not be decoded: \(reason)",
          bundle: .module
        )
    }
  }
}
