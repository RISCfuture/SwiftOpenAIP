public import Foundation

#if canImport(FoundationNetworking)
  public import FoundationNetworking
#endif

/**
 Downloads OpenAIP's public export files, which hold every record of one layer and country.

 The exports need no API key. They are listed by ``files()`` and fetched individually with
 ``records(_:country:errorCallback:)``, ``RCAirfieldAirspaces(country:errorCallback:)``, and
 ``specialRulesAreaAirspaces(country:errorCallback:)``, or together with
 ``dataset(countries:layers:errorCallback:)``.

 Files are read off the caller's actor. The error callbacks are called in the caller's
 isolation, with the problems in each file once that file has been read.
 */
public struct ExportDownloader: Sendable {

  /// The bucket that holds OpenAIP's exports.
  public static let defaultBaseURL = URL(string: "https://s3.openaip.net/openaip-system-exports/")!

  private static let maximumConcurrentDownloads = 8
  private static let listingVersion = "2"

  private let baseURL: URL
  private let fetcher: HTTPFetcher

  /**
   Creates a downloader that uses the platform's HTTP client.

   On Apple platforms that is the shared `URLSession`. On Linux it is AsyncHTTPClient,
   because the export host labels its files with a `Content-Encoding` of `utf-8`, which the
   `URLSession` of FoundationNetworking rejects.

   - Parameter baseURL: The bucket's URL, ending in a slash.
   */
  public init(baseURL: URL = defaultBaseURL) {
    self.baseURL = baseURL
    fetcher = .platformDefault
  }

  /**
   Creates a downloader that sends its requests through a session.

   On Linux, a session can list the exports but not download them: the export host labels
   its files with a `Content-Encoding` of `utf-8`, which the `URLSession` of
   FoundationNetworking rejects. Use ``init(baseURL:)`` there.

   - Parameters:
     - session: The session that performs requests.
     - baseURL: The bucket's URL, ending in a slash.
   */
  public init(session: URLSession, baseURL: URL = defaultBaseURL) {
    self.baseURL = baseURL
    fetcher = HTTPFetcher(session: session)
  }

  /**
   Lists the export files in the bucket.

   Only JSON files named `{country}_{layer}.json` for one of the ``Layer`` suffixes are
   included; the bucket's other formats and layers are ignored.

   - Returns: The files, sorted by country and then layer.
   - Throws: ``OpenAIPError`` if the listing can't be fetched or read.
   */
  public func files() async throws(OpenAIPError) -> [ExportFile] {
    var files = [ExportFile]()
    var token: String?
    var seenTokens = Set<String>()
    repeat {
      let data = try await fetcher.data(from: listingURL(continuationToken: token))
      let listing = try ExportListingParser.parse(data)
      files += listing.entries.compactMap { ExportFile($0, baseURL: baseURL) }
      token = listing.continuationToken
      if let token, !seenTokens.insert(token).inserted {
        throw .exportListingUnreadable(
          reason: String(localized: "The listing repeated a continuation token.", bundle: .module)
        )
      }
    } while token != nil
    return files.sorted {
      ($0.country.identifier, $0.layer.rawValue) < ($1.country.identifier, $1.layer.rawValue)
    }
  }

  /**
   Downloads one country's records of a layer.

   - Parameters:
     - type: The record type to read.
     - country: The country whose export to download.
     - errorCallback: Called for each record that can't be read in full. The record is
       skipped or the affected value omitted, and reading continues.
   - Returns: The records that could be read.
   - Throws: ``OpenAIPError/HTTPError(status:url:)`` if the export doesn't exist or can't be
     served, ``OpenAIPError/connectionFailed(url:reason:)`` if the request fails, or
     ``OpenAIPError/malformedJSON(reason:)`` if the file isn't a list of records.
   */
  public func records<R: OpenAIPRecord>(
    _ type: R.Type,
    country: Locale.Region,
    errorCallback: ((any Error) -> Void)? = nil
  ) async throws(OpenAIPError) -> [R] {
    let data = try await fetcher.data(from: exportURL(country: country, layer: type.layer))
    return try await ConcurrentParsing.parse(errorCallback: errorCallback) {
      report throws(OpenAIPError) in
      try R.records(from: data, errorCallback: report)
    }
  }

  /**
   Downloads one country's airspaces around RC airfields.

   - Parameters:
     - country: The country whose export to download.
     - errorCallback: Called for each airspace that can't be read in full. Problems are
       reported as belonging to ``Layer/RCAirfieldAirspaces``. The airspace is skipped or the
       affected value omitted, and reading continues.
   - Returns: The airspaces that could be read.
   - Throws: ``OpenAIPError/HTTPError(status:url:)`` if the export doesn't exist or can't be
     served, ``OpenAIPError/connectionFailed(url:reason:)`` if the request fails, or
     ``OpenAIPError/malformedJSON(reason:)`` if the file isn't a list of airspaces.
   */
  public func RCAirfieldAirspaces(
    country: Locale.Region,
    errorCallback: ((any Error) -> Void)? = nil
  ) async throws(OpenAIPError) -> [Airspace] {
    try await airspaces(country: country, layer: .RCAirfieldAirspaces, errorCallback: errorCallback)
  }

  /**
   Downloads one country's special rules areas as airspaces, with their vertical limits.

   - Parameters:
     - country: The country whose export to download.
     - errorCallback: Called for each airspace that can't be read in full. Problems are
       reported as belonging to ``Layer/specialRulesAreaAirspaces``. The airspace is skipped or
       the affected value omitted, and reading continues.
   - Returns: The airspaces that could be read.
   - Throws: ``OpenAIPError/HTTPError(status:url:)`` if the export doesn't exist or can't be
     served, ``OpenAIPError/connectionFailed(url:reason:)`` if the request fails, or
     ``OpenAIPError/malformedJSON(reason:)`` if the file isn't a list of airspaces.
   */
  public func specialRulesAreaAirspaces(
    country: Locale.Region,
    errorCallback: ((any Error) -> Void)? = nil
  ) async throws(OpenAIPError) -> [Airspace] {
    try await airspaces(
      country: country,
      layer: .specialRulesAreaAirspaces,
      errorCallback: errorCallback
    )
  }

  /**
   Downloads the exports of several countries and layers into one data set.

   The bucket's listing decides which exports exist, so countries with no export of a
   layer are skipped. Up to eight files are downloaded at once; records are added in
   country and layer order.

   - Parameters:
     - countries: The countries to download, or `nil` for every country.
     - layers: The layers to download.
     - errorCallback: Called for each record that can't be read in full. The record is
       skipped or the affected value omitted, and reading continues.
   - Returns: The records that could be read.
   - Throws: ``OpenAIPError`` if the listing or any file can't be downloaded or read.
   */
  public func dataset(
    countries: Set<Locale.Region>? = nil,
    layers: Set<Layer> = Set(Layer.allCases),
    errorCallback: ((any Error) -> Void)? = nil
  ) async throws(OpenAIPError) -> OpenAIPDataset {
    let wanted = try await files().filter {
      layers.contains($0.layer) && (countries?.contains($0.country) ?? true)
    }
    var dataset = OpenAIPDataset()
    try await load(wanted) { part, errors in
      dataset.append(contentsOf: part)
      if let errorCallback { errors.forEach(errorCallback) }
    }
    return dataset
  }

  private func listingURL(continuationToken: String?) -> URL {
    var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) ?? URLComponents()
    components.percentEncodedQuery =
      ([URLQueryItem(name: "list-type", value: Self.listingVersion)]
      + (continuationToken.map { [URLQueryItem(name: "continuation-token", value: $0)] } ?? []))
      .percentEncodedQuery
    return components.url ?? baseURL
  }

  /**
   Downloads an export file without reading it, for example to keep a copy.

   Read the data with ``OpenAIPDataset/read(data:layer:errorCallback:)``, or with the
   `records(from:errorCallback:)` method of the file's record type.

   - Parameter file: The file, as ``files()`` lists it.
   - Returns: The file's contents.
   - Throws: ``OpenAIPError/HTTPError(status:url:)`` if the export can't be downloaded, or
     ``OpenAIPError/connectionFailed(url:reason:)`` if the request fails.
   */
  public func data(of file: ExportFile) async throws(OpenAIPError) -> Data {
    try await fetcher.data(from: file.url)
  }

  /// Downloads one country's export of a layer of airspaces other than ``Layer/airspaces``,
  /// reporting problems as belonging to `layer`.
  private func airspaces(
    country: Locale.Region,
    layer: Layer,
    errorCallback: ((any Error) -> Void)?
  ) async throws(OpenAIPError) -> [Airspace] {
    let data = try await fetcher.data(from: exportURL(country: country, layer: layer))
    return try await ConcurrentParsing.parse(errorCallback: errorCallback) {
      report throws(OpenAIPError) in
      try Airspace.page(from: data, allowingArray: true, layer: layer, errorCallback: report)
        .items
    }
  }

  private func exportURL(country: Locale.Region, layer: Layer) -> URL {
    baseURL.appending(component: ExportFile.filename(country: country, layer: layer))
  }
}

extension ExportDownloader {

  /// A file's records, and the problems found reading them.
  private typealias LoadedFile = (dataset: OpenAIPDataset, errors: [any Error])

  private typealias Load = (index: Int, result: Result<LoadedFile, OpenAIPError>)

  /// Downloads and reads a file off the caller's actor.
  @concurrent
  private func load(_ file: ExportFile) async -> Result<LoadedFile, OpenAIPError> {
    let data: Data
    do throws(OpenAIPError) {
      data = try await self.data(of: file)
    } catch {
      return .failure(error)
    }
    let (result, errors) = ConcurrentParsing.collectingErrors { report throws(OpenAIPError) in
      var dataset = OpenAIPDataset()
      try dataset.read(data: data, layer: file.layer, errorCallback: report)
      return dataset
    }
    return result.map { ($0, errors) }
  }

  /**
   Downloads and reads `files` concurrently, and hands each one's records and problems to
   `handle` in the order of `files`, stopping at the first failure.
   */
  private func load(
    _ files: [ExportFile],
    handle: (OpenAIPDataset, [any Error]) -> Void
  ) async throws(OpenAIPError) {
    let outcome = await withTaskGroup(of: Load.self) { group in
      var started = 0
      var delivered = 0
      var finished = [Int: LoadedFile]()
      func startNext() {
        guard started < files.count else { return }
        let index = started
        started += 1
        group.addTask {
          await (index, load(files[index]))
        }
      }
      for _ in 0..<Self.maximumConcurrentDownloads { startNext() }
      while let (index, result) = await group.next() {
        switch result {
          case .failure(let error):
            group.cancelAll()
            return Result<Void, OpenAIPError>.failure(error)
          case .success(let loaded):
            finished[index] = loaded
        }
        startNext()
        while let loaded = finished.removeValue(forKey: delivered) {
          handle(loaded.dataset, loaded.errors)
          delivered += 1
        }
      }
      return .success(())
    }
    try outcome.get()
  }
}
