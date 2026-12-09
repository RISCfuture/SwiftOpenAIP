public import Foundation

/// An export file in OpenAIP's public bucket, as the bucket's listing describes it.
public struct ExportFile: Sendable, Hashable, Identifiable {

  /// The country whose records the file holds.
  public let country: Locale.Region

  /// The layer the file holds.
  public let layer: Layer

  /// When OpenAIP last wrote the file.
  public let lastModified: Date

  /// The file's size, in bytes.
  public let size: UInt64

  /// Where the file can be downloaded from.
  public let url: URL

  /// The file's name, such as `ch_apt.json`.
  public var id: String { url.lastPathComponent }

  /**
   Creates a description of an export file.

   - Parameters:
     - country: The country whose records the file holds.
     - layer: The layer the file holds.
     - lastModified: When OpenAIP last wrote the file.
     - size: The file's size, in bytes.
     - url: Where the file can be downloaded from.
   */
  public init(country: Locale.Region, layer: Layer, lastModified: Date, size: UInt64, url: URL) {
    self.country = country
    self.layer = layer
    self.lastModified = lastModified
    self.size = size
    self.url = url
  }

  /**
   Describes a listed object, if it is a JSON export of a known layer.

   - Parameters:
     - entry: The listed object.
     - baseURL: The bucket's URL.
   */
  init?(_ entry: ExportListingParser.Entry, baseURL: URL) {
    let filename = entry.key
    guard let layer = Layer(exportFilename: filename),
      let separator = filename.firstIndex(of: "_"),
      let country = ValueParsing.region(filename[..<separator].uppercased()),
      let lastModified = ValueParsing.date(entry.lastModified),
      let size = UInt64(entry.size)
    else { return nil }
    self.init(
      country: country,
      layer: layer,
      lastModified: lastModified,
      size: size,
      url: baseURL.appending(component: filename)
    )
  }

  /// The name of a country's export file for a layer, such as `ch_apt.json`.
  static func filename(country: Locale.Region, layer: Layer) -> String {
    "\(country.identifier.lowercased())_\(layer.rawValue).json"
  }
}
