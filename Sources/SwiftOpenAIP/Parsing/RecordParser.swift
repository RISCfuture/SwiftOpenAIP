public import Foundation

/**
 Reads one type of record from JSON.

 SwiftOpenAIP creates the parser of each of its record types, and there is no way to create
 another, so only SwiftOpenAIP's record types can conform to ``OpenAIPRecord``.
 */
public struct RecordParser<Record: OpenAIPRecord>: Sendable {
  typealias Report = (any Error) -> Void

  /// Decodes a page envelope, or, if allowed, a bare array, reporting problems as the given
  /// layer's.
  let decodePage:
    @Sendable (Data, _ allowingArray: Bool, Layer, @escaping Report) throws(OpenAIPError) ->
      Page<Record>

  /// Decodes a single record, reporting problems as the given layer's.
  let decodeRecord: @Sendable (Data, Layer, @escaping Report) throws(OpenAIPError) -> Record?

  init() where Record: RecordParsing {
    decodePage = { data, allowingArray, layer, report throws(OpenAIPError) in
      try RecordDecoder<Record>(layer: layer, report: report)
        .page(from: data, allowingArray: allowingArray)
    }
    decodeRecord = { data, layer, report throws(OpenAIPError) in
      try RecordDecoder<Record>(layer: layer, report: report).record(from: data)
    }
  }
}
