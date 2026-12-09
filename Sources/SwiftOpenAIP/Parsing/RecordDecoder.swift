import Foundation

/**
 Decodes the records of one type from an export file or a Core API response, and builds each
 one, reporting the records that can't be read and keeping the rest.
 */
struct RecordDecoder<Record: RecordParsing> {

  /// The layer problems are reported as belonging to.
  let layer: Layer

  /// Receives problems with individual records.
  let report: (any Error) -> Void

  /**
   Creates a decoder.

   - Parameters:
     - layer: The layer problems are reported as belonging to.
     - report: Receives problems with individual records.
   */
  init(layer: Layer = Record.layer, report: @escaping (any Error) -> Void) {
    self.layer = layer
    self.report = report
  }

  /**
   Decodes a page envelope, or a bare array as a single page holding every record.

   - Parameters:
     - data: The JSON to decode.
     - allowingArray: Whether a bare array is accepted.
   - Throws: ``OpenAIPError/malformedJSON(reason:)`` if the data is neither, or is a bare
     array when `allowingArray` is not set.
   */
  func page(from data: Data, allowingArray: Bool) throws(OpenAIPError) -> Page<Record> {
    switch try decode(RawPayload<Record.Raw>.self, from: data) {
      case .array(let elements):
        guard allowingArray else {
          throw .malformedJSON(
            reason: String(localized: "Expected a page of records, not an array.", bundle: .module)
          )
        }
        let count = UInt(elements.count)
        return Page(
          page: 1,
          limit: count,
          totalCount: count,
          totalPages: 1,
          nextPage: nil,
          items: build(elements)
        )
      case .page(let page):
        return Page(
          page: page.page,
          limit: page.limit,
          totalCount: page.totalCount,
          totalPages: page.totalPages,
          nextPage: page.nextPage,
          items: build(page.items)
        )
    }
  }

  /// Decodes and builds a single record, or reports why it can't be read.
  func record(from data: Data) throws(OpenAIPError) -> Record? {
    build(try decode(LossyElement<Record.Raw>.self, from: data), index: 0)
  }

  private func decode<T: Decodable>(_ type: T.Type, from data: Data) throws(OpenAIPError) -> T {
    do {
      return try JSONDecoder.openAIP.decode(type, from: data)
    } catch {
      throw .malformedJSON(reason: DecodingFailure(error).reason)
    }
  }

  private func build(_ elements: [LossyElement<Record.Raw>]) -> [Record] {
    elements.enumerated().compactMap { build($1, index: $0) }
  }

  private func build(_ element: LossyElement<Record.Raw>, index: Int) -> Record? {
    let raw: Record.Raw
    switch element.result {
      case .success(let decoded): raw = decoded
      case .failure(let error):
        report(
          OpenAIPRecordError.undecodable(
            layer: layer,
            index: index,
            reason: error.reason
          )
        )
        return nil
    }
    guard let id = element.id, !id.isEmpty else {
      report(
        OpenAIPRecordError.undecodable(
          layer: layer,
          index: index,
          reason: String(localized: "The record has no _id.", bundle: .module)
        )
      )
      return nil
    }
    return Record.build(raw, context: RecordContext(layer: layer, id: id, report: report))
  }
}

/// Reads export files from disk.
enum RecordFile {

  /**
   The contents of a local file.

   - Throws: ``OpenAIPError/fileNotFound(_:)`` if the file can't be read.
   */
  static func contents(of url: URL) throws(OpenAIPError) -> Data {
    do {
      return try Data(contentsOf: url, options: .mappedIfSafe)
    } catch {
      throw .fileNotFound(url)
    }
  }
}

/// Either shape the records of a layer come in.
enum RawPayload<Raw: Decodable>: Decodable {

  /// A bare array, as in an export file.
  case array([LossyElement<Raw>])

  /// A page envelope, as the Core API returns.
  case page(RawPage<Raw>)

  init(from decoder: any Decoder) throws {
    let container = try decoder.singleValueContainer()
    if let elements = try? container.decode([LossyElement<Raw>].self) {
      self = .array(elements)
    } else {
      self = .page(try container.decode(RawPage<Raw>.self))
    }
  }
}

/// A Core API page envelope.
struct RawPage<Raw: Decodable>: Decodable {
  let page: UInt
  let limit: UInt
  let totalCount: UInt
  let totalPages: UInt
  let nextPage: UInt?
  let items: [LossyElement<Raw>]
}

/**
 One element of a record array, decoded without failing the array: the outcome of decoding
 it, and its `_id` where it has one.
 */
struct LossyElement<Raw: Decodable>: Decodable {

  /// The element's `_id`.
  let id: String?

  /// The decoded element, or why it could not be decoded.
  let result: Result<Raw, DecodingFailure>

  init(from decoder: any Decoder) {
    id = try? decoder.container(keyedBy: IDKey.self).decodeIfPresent(String.self, forKey: .id)
    do {
      result = .success(try Raw(from: decoder))
    } catch {
      result = .failure(DecodingFailure(error, relativeTo: decoder.codingPath))
    }
  }

  private enum IDKey: String, CodingKey {
    case id = "_id"
  }
}

/// Why JSON could not be decoded.
struct DecodingFailure: Error {

  /// The path to the value at fault, and the decoder's description of the problem.
  let reason: String

  /**
   Describes a decoding error.

   - Parameters:
     - error: The error the decoder threw.
     - base: The coding path of the value being decoded; the path to the value at fault is
       given relative to it.
   */
  init(_ error: any Error, relativeTo base: [any CodingKey] = []) {
    guard let error = error as? DecodingError, let context = Self.context(of: error) else {
      reason = error.localizedDescription
      return
    }
    let path = context.codingPath.dropFirst(base.count).map(Self.pathComponent).joined()
    reason = path.isEmpty ? context.debugDescription : "\(path): \(context.debugDescription)"
  }

  private static func pathComponent(_ key: any CodingKey) -> String {
    key.intValue.map { "[\($0)]" } ?? ".\(key.stringValue)"
  }

  private static func context(of error: DecodingError) -> DecodingError.Context? {
    switch error {
      case .typeMismatch(_, let context), .valueNotFound(_, let context),
        .keyNotFound(_, let context), .dataCorrupted(let context):
        context
      @unknown default:
        nil
    }
  }
}

extension JSONDecoder {

  /// A decoder for OpenAIP JSON, which writes dates in ISO 8601 with or without fractional
  /// seconds.
  static var openAIP: JSONDecoder {
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .custom { decoder in
      let container = try decoder.singleValueContainer()
      let text = try container.decode(String.self)
      guard let date = ValueParsing.date(text) else {
        throw DecodingError.dataCorruptedError(
          in: container,
          debugDescription: "“\(text)” is not an ISO 8601 date."
        )
      }
      return date
    }
    return decoder
  }
}
