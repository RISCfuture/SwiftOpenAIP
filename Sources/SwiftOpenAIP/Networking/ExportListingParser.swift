import Foundation

#if canImport(FoundationXML)
  import FoundationXML
#endif

/// Reads one page of an S3 `ListObjectsV2` response.
final class ExportListingParser: NSObject, XMLParserDelegate {

  private static let wantedElements: Set<String> = [
    "Key", "LastModified", "ETag", "Size", "IsTruncated", "NextContinuationToken", "Message"
  ]

  private var entries = [Entry]()
  private var entry: Entry?
  private var text = ""
  private var isTruncated = false
  private var continuationToken: String?
  private var errorMessage: String?
  private var rootName: String?

  /**
   Reads a listing page.

   - Parameter data: The response body.
   - Throws: ``OpenAIPError/exportListingUnreadable(reason:)`` if the body isn't a listing.
   */
  static func parse(_ data: Data) throws(OpenAIPError) -> Listing {
    let delegate = ExportListingParser()
    let parser = XMLParser(data: data)
    #if canImport(Darwin)
      // Darwin declares `XMLParser.delegate` unowned(unsafe); `delegate` outlives the parse below.
      unsafe parser.delegate = delegate
    #else
      parser.delegate = delegate
    #endif
    let succeeded = parser.parse()
    guard delegate.rootName == "ListBucketResult" else {
      throw .exportListingUnreadable(
        reason: delegate.errorMessage ?? parser.parserError?.localizedDescription
          ?? String(localized: "The response is not a bucket listing.", bundle: .module)
      )
    }
    guard succeeded else {
      throw .exportListingUnreadable(reason: parser.parserError?.localizedDescription ?? "")
    }
    guard !delegate.isTruncated || delegate.continuationToken != nil else {
      throw .exportListingUnreadable(
        reason: String(localized: "A truncated listing has no continuation token.", bundle: .module)
      )
    }
    return Listing(
      entries: delegate.entries,
      continuationToken: delegate.isTruncated ? delegate.continuationToken : nil
    )
  }

  func parser(
    _: XMLParser,
    didStartElement elementName: String,
    namespaceURI _: String?,
    qualifiedName _: String?,
    attributes _: [String: String] = [:]
  ) {
    rootName = rootName ?? elementName
    text = ""
    if elementName == "Contents" { entry = Entry() }
  }

  func parser(_: XMLParser, foundCharacters string: String) {
    text += string
  }

  func parser(
    _: XMLParser,
    didEndElement elementName: String,
    namespaceURI _: String?,
    qualifiedName _: String?
  ) {
    if elementName == "Contents", let entry {
      entries.append(entry)
      self.entry = nil
    } else if Self.wantedElements.contains(elementName) {
      store(text, forElement: elementName)
    }
    text = ""
  }

  private func store(_ value: String, forElement elementName: String) {
    switch elementName {
      case "Key": entry?.key = value
      case "LastModified": entry?.lastModified = value
      case "ETag": entry?.entityTag = value.trimmingCharacters(in: ["\""])
      case "Size": entry?.size = value
      case "IsTruncated": isTruncated = value == "true"
      case "NextContinuationToken": continuationToken = value
      case "Message": errorMessage = value
      default: break
    }
  }

  /// An object in the listing.
  struct Entry: Sendable, Hashable {
    var key = ""
    var lastModified = ""
    var entityTag: String?
    var size = ""
  }

  /// One page of the listing.
  struct Listing: Sendable {
    let entries: [Entry]

    /// The token that requests the next page, or `nil` if this is the last page.
    let continuationToken: String?
  }
}
