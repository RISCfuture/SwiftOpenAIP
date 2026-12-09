public import Foundation

#if canImport(FoundationNetworking)
  public import FoundationNetworking
#endif

/**
 A client for OpenAIP's Core API, which serves the same records as the exports and can narrow
 them with a filter.

 Requests are authenticated with an API key, which OpenAIP issues to registered users. The API
 rejects a request without a key with status 403 and code `auth/forbidden`, and one with a key
 it doesn't recognize with status 404 and code `app/not-found`, the same as a missing record.

 Responses are read off the caller's actor. The error callbacks are called in the caller's
 isolation, with the problems in each response once that response has been read.
 */
public struct CoreAPIClient: Sendable {

  /// The Core API's production server.
  public static let defaultBaseURL = URL(string: "https://api.core.openaip.net/api")!

  private static let apiKeyHeader = "x-openaip-api-key"
  private static let firstPage: UInt = 1

  private let apiKey: String
  private let baseURL: URL
  private let fetcher: HTTPFetcher

  /**
   Creates a client.

   - Parameters:
     - apiKey: The API key to authenticate requests with.
     - session: The session that performs requests.
     - baseURL: The API's URL, without a trailing slash.
   */
  public init(
    apiKey: String,
    session: URLSession = .shared,
    baseURL: URL = defaultBaseURL
  ) {
    self.apiKey = apiKey
    self.baseURL = baseURL
    fetcher = HTTPFetcher(session: session)
  }

  /// The URL path components of a layer's endpoint.
  private static func path(of layer: Layer) -> [String] {
    switch layer {
      case .airports: ["airports"]
      case .airspaces: ["airspaces"]
      case .navaids: ["navaids"]
      case .reportingPoints: ["reporting-points"]
      case .obstacles: ["obstacles"]
      case .hotspots: ["hotspots"]
      case .hangGlidingSites: ["hang-glidings"]
      case .RCAirfields: ["rc-airfields"]
      case .RCAirfieldAirspaces: ["rc-airfields", "airspaces"]
      case .specialRulesAreas: ["special-rules-areas"]
      case .specialRulesAreaAirspaces: ["special-rules-areas", "airspaces"]
    }
  }

  private static func apiError(status: Int, body: Data) -> OpenAIPError? {
    (try? JSONDecoder().decode(ErrorBody.self, from: body)).map {
      .APIError(status: $0.status ?? status, code: $0.code ?? "", message: $0.message)
    }
  }

  /**
   Fetches one record.

   - Parameters:
     - type: The record type.
     - id: The record's OpenAIP identifier.
     - errorCallback: Called if the record can't be read in full.
   - Returns: The record, or `nil` if it can't be read; the reason is passed to
     `errorCallback`.
   - Throws: ``OpenAIPError/APIError(status:code:message:)`` if the API rejects the request,
     for example because no record has this identifier,
     ``OpenAIPError/HTTPError(status:url:)`` if it fails without explaining why,
     ``OpenAIPError/connectionFailed(url:reason:)`` if the request fails, or
     ``OpenAIPError/malformedJSON(reason:)`` if the response isn't a record.
   */
  public func record<R: OpenAIPRecord>(
    _ type: R.Type,
    id: String,
    errorCallback: ((any Error) -> Void)? = nil
  ) async throws(OpenAIPError) -> R? {
    let data = try await get(endpointURL(path: Self.path(of: type.layer) + [id]))
    return try await ConcurrentParsing.parse(errorCallback: errorCallback) {
      report throws(OpenAIPError) in
      try R.record(from: data, errorCallback: report)
    }
  }

  /**
   Fetches one page of the records that match a filter.

   - Parameters:
     - type: The record type.
     - filter: The criteria records must match.
     - page: The page to fetch, counting from 1.
     - limit: The most records a page holds, or `nil` for the API's default. The API rejects a
       limit above 1,000.
     - errorCallback: Called for each record that can't be read in full.
   - Throws: ``OpenAIPError/APIError(status:code:message:)`` if the API rejects the request,
     ``OpenAIPError/HTTPError(status:url:)`` if it fails without explaining why,
     ``OpenAIPError/connectionFailed(url:reason:)`` if the request fails, or
     ``OpenAIPError/malformedJSON(reason:)`` if the response isn't a page of records.
   */
  public func page<R: OpenAIPRecord>(
    _ type: R.Type,
    filter: R.Filter = R.Filter(),
    page: UInt = 1,
    limit: UInt? = nil,
    errorCallback: ((any Error) -> Void)? = nil
  ) async throws(OpenAIPError) -> Page<R> {
    try await fetchPage(
      layer: type.layer,
      filter: filter,
      page: page,
      limit: limit,
      errorCallback: errorCallback
    )
  }

  /**
   Fetches every record that matches a filter, page after page.

   - Parameters:
     - type: The record type.
     - filter: The criteria records must match.
     - errorCallback: Called for each record that can't be read in full.
   - Throws: ``OpenAIPError/APIError(status:code:message:)`` if the API rejects a request,
     ``OpenAIPError/HTTPError(status:url:)`` if one fails without explaining why,
     ``OpenAIPError/connectionFailed(url:reason:)`` if one fails,
     ``OpenAIPError/malformedJSON(reason:)`` if a response isn't a page of records, or
     ``OpenAIPError/pagingUnsupported(url:totalCount:)`` if the API answers with a page other
     than the one asked for, or names a next page that doesn't follow it.
   */
  public func records<R: OpenAIPRecord>(
    _ type: R.Type,
    filter: R.Filter = R.Filter(),
    errorCallback: ((any Error) -> Void)? = nil
  ) async throws(OpenAIPError) -> [R] {
    try await allPages(
      layer: type.layer,
      filter: filter,
      errorCallback: errorCallback
    )
  }

  /**
   Fetches the airspaces OpenAIP draws around RC airfields.

   The endpoint returns at most 1,000 airspaces, and only ever its first page, so a query that
   matches more, such as one for every country, fails. The airspaces' identifiers differ from
   those in the exports.

   - Parameters:
     - filter: The criteria the airspaces must match.
     - errorCallback: Called for each airspace that can't be read in full. Problems are
       reported as belonging to ``Layer/RCAirfieldAirspaces``.
   - Throws: ``OpenAIPError/APIError(status:code:message:)`` if the API rejects a request,
     ``OpenAIPError/HTTPError(status:url:)`` if one fails without explaining why,
     ``OpenAIPError/connectionFailed(url:reason:)`` if one fails,
     ``OpenAIPError/malformedJSON(reason:)`` if a response isn't a page of airspaces, or
     ``OpenAIPError/pagingUnsupported(url:totalCount:)`` if the query matches more airspaces
     than one response holds.
   */
  public func RCAirfieldAirspaces(
    filter: RCAirfieldAirspaceFilter = RCAirfieldAirspaceFilter(),
    errorCallback: ((any Error) -> Void)? = nil
  ) async throws(OpenAIPError) -> [Airspace] {
    try await allPages(
      layer: .RCAirfieldAirspaces,
      filter: filter,
      errorCallback: errorCallback
    )
  }

  /**
   Fetches the airspaces OpenAIP makes from special rules areas.

   The endpoint returns at most 1,000 airspaces, and only ever its first page, so a query that
   matches more, such as one for every country or for a country with many special rules areas,
   fails. The airspaces' identifiers are generated for each response, so they differ from
   those in the exports and from one request to the next.

   - Parameters:
     - filter: The criteria the airspaces must match.
     - errorCallback: Called for each airspace that can't be read in full. Problems are
       reported as belonging to ``Layer/specialRulesAreaAirspaces``.
   - Throws: ``OpenAIPError/APIError(status:code:message:)`` if the API rejects a request,
     ``OpenAIPError/HTTPError(status:url:)`` if one fails without explaining why,
     ``OpenAIPError/connectionFailed(url:reason:)`` if one fails,
     ``OpenAIPError/malformedJSON(reason:)`` if a response isn't a page of airspaces, or
     ``OpenAIPError/pagingUnsupported(url:totalCount:)`` if the query matches more airspaces
     than one response holds.
   */
  public func specialRulesAreaAirspaces(
    filter: SpecialRulesAreaAirspaceFilter = SpecialRulesAreaAirspaceFilter(),
    errorCallback: ((any Error) -> Void)? = nil
  ) async throws(OpenAIPError) -> [Airspace] {
    try await allPages(
      layer: .specialRulesAreaAirspaces,
      filter: filter,
      errorCallback: errorCallback
    )
  }

  /**
   Downloads an image attached to a record.

   - Parameter filename: The image's ``Image/filename``.
   - Returns: The image file's contents.
   - Throws: ``OpenAIPError/APIError(status:code:message:)`` if the API rejects the request,
     ``OpenAIPError/HTTPError(status:url:)`` if it fails without explaining why, or
     ``OpenAIPError/connectionFailed(url:reason:)`` if the request fails.
   */
  public func image(filename: String) async throws(OpenAIPError) -> Data {
    try await get(endpointURL(path: ["files", "images", filename]))
  }
}

extension CoreAPIClient {

  private func allPages<R: OpenAIPRecord, F: RecordFilter>(
    layer: Layer,
    filter: F,
    errorCallback: ((any Error) -> Void)?
  ) async throws(OpenAIPError) -> [R] {
    var records = [R]()
    var next: UInt? = Self.firstPage
    while let number = next {
      let url = pageURL(layer: layer, filter: filter, page: number, limit: nil)
      let page: Page<R> = try await fetchPage(url: url, layer: layer, errorCallback: errorCallback)
      guard page.page == number, page.nextPage.map({ $0 > number }) ?? true else {
        throw .pagingUnsupported(url: url, totalCount: page.totalCount)
      }
      records += page.items
      next = page.nextPage
    }
    return records
  }

  private func fetchPage<R: OpenAIPRecord, F: RecordFilter>(
    layer: Layer,
    filter: F,
    page: UInt,
    limit: UInt?,
    errorCallback: ((any Error) -> Void)?
  ) async throws(OpenAIPError) -> Page<R> {
    try await fetchPage(
      url: pageURL(layer: layer, filter: filter, page: page, limit: limit),
      layer: layer,
      errorCallback: errorCallback
    )
  }

  private func fetchPage<R: OpenAIPRecord>(
    url: URL,
    layer: Layer,
    errorCallback: ((any Error) -> Void)?
  ) async throws(OpenAIPError) -> Page<R> {
    let data = try await get(url)
    return try await ConcurrentParsing.parse(errorCallback: errorCallback) {
      report throws(OpenAIPError) in
      try R.page(from: data, layer: layer, errorCallback: report)
    }
  }

  private func pageURL<F: RecordFilter>(
    layer: Layer,
    filter: F,
    page: UInt,
    limit: UInt?
  ) -> URL {
    let paging =
      [URLQueryItem(name: "page", value: String(page))]
      + (limit.map { [URLQueryItem(name: "limit", value: String($0))] } ?? [])
    return endpointURL(path: Self.path(of: layer), queryItems: paging + filter.queryItems)
  }

  private func endpointURL(path: [String], queryItems: [URLQueryItem] = []) -> URL {
    let url = path.reduce(baseURL) { $0.appending(component: $1) }
    guard !queryItems.isEmpty,
      var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
    else { return url }
    components.percentEncodedQuery = queryItems.percentEncodedQuery
    return components.url ?? url
  }

  private func get(_ url: URL) async throws(OpenAIPError) -> Data {
    try await fetcher.data(
      from: url,
      headers: [Self.apiKeyHeader: apiKey],
      interpretError: Self.apiError
    )
  }

  private struct ErrorBody: Decodable {
    let message: String
    let code: String?
    let status: Int?
  }
}
