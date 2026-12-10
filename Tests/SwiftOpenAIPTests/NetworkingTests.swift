import Foundation
import Testing

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

@testable import SwiftOpenAIP

private func queryValue(_ name: String, in request: URLRequest) -> String? {
  request.url.flatMap { URLComponents(url: $0, resolvingAgainstBaseURL: false) }?
    .queryItems?.first { $0.name == name }?.value
}

@Suite
struct `Export listing` {
  private func listingStub() -> StubURLProtocol.Stub {
    .init { request in
      let page = queryValue("continuation-token", in: request) == nil ? "page1" : "page2"
      return (try? .fixture("listing-\(page).xml")) ?? StubResponse(status: 500)
    }
  }

  @Test
  func `follows continuation tokens and keeps only known JSON exports`() async throws {
    let stub = listingStub()
    let files = try await ExportDownloader(session: stub.session, baseURL: stub.baseURL).files()

    #expect(
      files.map(\.id) == [
        "ch_apt.json", "ch_asp.json", "ch_raa.json", "de_rca.json", "xk_nav.json"
      ]
    )
    #expect(stub.requests.count == 2)
  }

  @Test
  func `describes each file`() async throws {
    let stub = listingStub()
    let files = try await ExportDownloader(session: stub.session, baseURL: stub.baseURL).files()
    let airspaces = try #require(files.first { $0.layer == .airspaces })

    #expect(airspaces.country == Locale.Region("CH"))
    #expect(airspaces.size == 5678)
    #expect(airspaces.lastModified == Date(timeIntervalSince1970: 1_796_778_143))
    #expect(airspaces.entityTag == "8be98ff1c00a422982434327765381fa")
    #expect(airspaces.url == stub.baseURL.appending(component: "ch_asp.json"))
  }

  @Test
  func `requests the listing with an encoded continuation token`() async throws {
    let stub = listingStub()
    _ = try await ExportDownloader(session: stub.session, baseURL: stub.baseURL).files()
    let queries = stub.requests.compactMap { $0.url?.query(percentEncoded: true) }

    #expect(queries == ["list-type=2", "list-type=2&continuation-token=1abc%2B%2F%3Dtoken"])
  }

  @Test
  func `throws when the listing is an S3 error`() async throws {
    let stub = StubURLProtocol.Stub { _ in (try? .fixture("listing-error.xml")) ?? .init() }
    let error = await #expect(throws: OpenAIPError.self) {
      try await ExportDownloader(session: stub.session, baseURL: stub.baseURL).files()
    }

    guard case let .exportListingUnreadable(reason) = error else {
      Issue.record("Unexpected error \(String(describing: error))")
      return
    }
    #expect(reason == "Access Denied")
  }

  @Test
  func `throws when the listing repeats a continuation token`() async throws {
    let stub = StubURLProtocol.Stub { _ in (try? .fixture("listing-page1.xml")) ?? .init() }
    let error = await #expect(throws: OpenAIPError.self) {
      try await ExportDownloader(session: stub.session, baseURL: stub.baseURL).files()
    }

    guard case .exportListingUnreadable = error else {
      Issue.record("Unexpected error \(String(describing: error))")
      return
    }
    #expect(stub.requests.count == 2)
  }

  @Test
  func `throws an HTTP error for a failed listing request`() async throws {
    let stub = StubURLProtocol.Stub { _ in .init(status: 503) }
    let error = await #expect(throws: OpenAIPError.self) {
      try await ExportDownloader(session: stub.session, baseURL: stub.baseURL).files()
    }

    guard case let .HTTPError(status, _) = error else {
      Issue.record("Unexpected error \(String(describing: error))")
      return
    }
    #expect(status == 503)
  }
}

@Suite
struct `Export downloads` {
  private func exportStub() -> StubURLProtocol.Stub {
    .init { request in
      let name = request.url?.lastPathComponent ?? ""
      switch name {
        case "ch_obs.json", "de_obs.json":
          return (try? .fixture("api-obstacles-page2.json")) ?? .init(status: 500)
        case "fr_obs.json":
          return .init(status: 404)
        default:
          let listing = ["ch_obs", "ch_apt", "de_obs", "fr_obs"]
            .map {
              "<Contents><Key>\($0).json</Key><LastModified>2026-12-09T01:02:22.259Z</LastModified><Size>1</Size></Contents>"
            }
            .joined()
          return .init(
            body: Data(
              "<ListBucketResult><IsTruncated>false</IsTruncated>\(listing)</ListBucketResult>".utf8
            )
          )
      }
    }
  }

  @Test
  func `fetches one country's records of a layer`() async throws {
    let stub = exportStub()
    let obstacles = try await ExportDownloader(session: stub.session, baseURL: stub.baseURL)
      .records(Obstacle.self, country: Locale.Region("CH"))

    #expect(obstacles.count == 1)
    #expect(stub.requests.map { $0.url?.lastPathComponent } == ["ch_obs.json"])
  }

  @Test
  func `throws an HTTP error for a missing export`() async throws {
    let stub = exportStub()
    let error = await #expect(throws: OpenAIPError.self) {
      try await ExportDownloader(session: stub.session, baseURL: stub.baseURL)
        .records(Obstacle.self, country: Locale.Region("FR"))
    }

    guard case let .HTTPError(status, url) = error else {
      Issue.record("Unexpected error \(String(describing: error))")
      return
    }
    #expect(status == 404)
    #expect(url.lastPathComponent == "fr_obs.json")
  }

  @Test
  func `reads only the requested countries and layers into a data set`() async throws {
    let stub = exportStub()
    let dataset = try await ExportDownloader(session: stub.session, baseURL: stub.baseURL)
      .dataset(countries: [Locale.Region("CH"), Locale.Region("DE")], layers: [.obstacles])

    #expect(dataset.obstacles.count == 2)
    #expect(dataset.airports.isEmpty)
    let downloads = Set(stub.requests.compactMap { $0.url?.lastPathComponent })
    #expect(downloads == ["", "ch_obs.json", "de_obs.json"])
  }

  @Test
  func `stops with the error of a failed download`() async throws {
    let stub = exportStub()
    let error = await #expect(throws: OpenAIPError.self) {
      try await ExportDownloader(session: stub.session, baseURL: stub.baseURL)
        .dataset(layers: [.obstacles])
    }

    guard case let .HTTPError(status, _) = error else {
      Issue.record("Unexpected error \(String(describing: error))")
      return
    }
    #expect(status == 404)
  }
}

@Suite
struct `Core API client` {
  /// A fixture page renumbered as the first of two, which is what an endpoint that ignores
  /// paging returns for any page, naming `nextPage` as the page after it.
  private static func firstOfTwoPages(fixture: String, nextPage: UInt = 2) -> StubResponse {
    guard let data = try? Data(contentsOf: Fixtures.url(fixture)),
      var envelope = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    else { return .init(status: 500) }
    envelope["page"] = 1
    envelope["totalCount"] = 1_001
    envelope["totalPages"] = 2
    envelope["nextPage"] = nextPage
    return (try? JSONSerialization.data(withJSONObject: envelope)).map { .init(body: $0) }
      ?? .init(status: 500)
  }

  private func apiStub() -> StubURLProtocol.Stub {
    .init(path: "/api") { request in
      let path = request.url?.path(percentEncoded: false) ?? ""
      let fixture: String
      switch path {
        case "/api/obstacles":
          fixture =
            queryValue("page", in: request) == "2"
            ? "api-obstacles-page2.json" : "api-obstacles-page1.json"
        case "/api/obstacles/abc": fixture = "api-obstacle.json"
        case "/api/rc-airfields/airspaces":
          guard queryValue("country", in: request) == nil else {
            fixture = "api-rc-airspaces.json"
            break
          }
          return Self.firstOfTwoPages(fixture: "api-rc-airspaces.json")
        case "/api/special-rules-areas/airspaces":
          return Self.firstOfTwoPages(fixture: "api-rc-airspaces.json", nextPage: 1)
        case "/api/files/images/a b.jpg": return .init(body: Data([1, 2, 3]))
        default: fixture = "api-error.json"
      }
      return (try? .fixture(fixture, status: fixture == "api-error.json" ? 404 : 200))
        ?? .init(status: 500)
    }
  }

  private func client(_ stub: StubURLProtocol.Stub) -> CoreAPIClient {
    CoreAPIClient(apiKey: "secret", session: stub.session, baseURL: stub.baseURL)
  }

  @Test
  func `authenticates with the API key header`() async throws {
    let stub = apiStub()
    _ = try await client(stub).record(Obstacle.self, id: "abc")

    #expect(stub.requests.first?.value(forHTTPHeaderField: "x-openaip-api-key") == "secret")
  }

  @Test
  func `fetches a record by identifier`() async throws {
    let stub = apiStub()
    let obstacle = try await client(stub).record(Obstacle.self, id: "abc")

    #expect(obstacle?.id == "6888ae4aa176cff2c183e932")
  }

  @Test
  func `sends the page, limit and filter as query items`() async throws {
    let stub = apiStub()
    let filter = ObstacleFilter(common: CommonFilter(country: Locale.Region("CH"), search: "a+b&ü"))
    let page = try await client(stub).page(Obstacle.self, filter: filter, page: 1, limit: 2)
    let query = try #require(stub.requests.first?.url?.query(percentEncoded: true))

    #expect(query.hasPrefix("page=1&limit=2&"))
    #expect(query.contains("country=CH"))
    #expect(query.contains("search=a%2Bb%26%C3%BC"))
    #expect(page.items.count == 2)
    #expect(page.nextPage == 2)
    #expect(page.totalCount == 3)
  }

  @Test
  func `walks every page`() async throws {
    let stub = apiStub()
    let obstacles = try await client(stub).records(Obstacle.self)

    #expect(obstacles.count == 3)
    #expect(
      stub.requests.compactMap { $0.url?.query(percentEncoded: true) } == ["page=1", "page=2"]
    )
  }

  @Test
  func `fetches the airspaces around RC airfields`() async throws {
    let stub = apiStub()
    let airspaces = try await client(stub).RCAirfieldAirspaces(
      filter: RCAirfieldAirspaceFilter(country: Locale.Region("DE"))
    )

    #expect(airspaces.count == 1)
    #expect(
      stub.requests.compactMap { $0.url?.query(percentEncoded: true) } == ["page=1&country=DE"]
    )
  }

  @Test
  func `throws when the API answers with a page other than the one asked for`() async throws {
    let stub = apiStub()
    let error = await #expect(throws: OpenAIPError.self) {
      try await client(stub).RCAirfieldAirspaces()
    }

    guard case let .pagingUnsupported(url, totalCount) = error else {
      Issue.record("Unexpected error \(String(describing: error))")
      return
    }
    #expect(totalCount == 1_001)
    #expect(url.query(percentEncoded: true) == "page=2")
  }

  @Test
  func `throws when a page names itself as the next page`() async throws {
    let stub = apiStub()
    let error = await #expect(throws: OpenAIPError.self) {
      try await client(stub).specialRulesAreaAirspaces()
    }

    guard case let .pagingUnsupported(url, _) = error else {
      Issue.record("Unexpected error \(String(describing: error))")
      return
    }
    #expect(url.query(percentEncoded: true) == "page=1")
    #expect(stub.requests.count == 1)
  }

  @Test(arguments: [
    ("https://api.core.openaip.net/api/airports?page=2", "secret"),
    ("https://elsewhere.example/api/airports", nil),
    ("http://api.core.openaip.net/api/airports", nil)
  ])
  func `keeps the API key only on redirects to the same origin`(
    target: String,
    expectedKey: String?
  ) throws {
    var request = URLRequest(url: try #require(URL(string: target)))
    request.setValue("secret", forHTTPHeaderField: "x-openaip-api-key")
    let origin = URL(string: "https://api.core.openaip.net/api/airports")
    let redirected = RedirectGuard(protectedHeaders: ["x-openaip-api-key"])
      .redirect(request, from: origin)

    #expect(redirected.value(forHTTPHeaderField: "x-openaip-api-key") == expectedKey)
  }

  @Test
  func `downloads an image by file name`() async throws {
    let stub = apiStub()
    let data = try await client(stub).image(filename: "a b.jpg")

    #expect(data == Data([1, 2, 3]))
    #expect(stub.requests.first?.url?.path(percentEncoded: true) == "/api/files/images/a%20b.jpg")
  }

  @Test
  func `throws the API's error`() async throws {
    let stub = apiStub()
    let error = await #expect(throws: OpenAIPError.self) {
      try await client(stub).record(Obstacle.self, id: "missing")
    }

    guard case let .APIError(status, code, message) = error else {
      Issue.record("Unexpected error \(String(describing: error))")
      return
    }
    #expect(status == 404)
    #expect(code == "app/not-found")
    #expect(message == "Failed to load user permissions. Not Found")
  }

  @Test
  func `throws an HTTP error when the failure body is not the API's error`() async throws {
    let stub = StubURLProtocol.Stub { _ in .init(status: 502, body: Data("<html>".utf8)) }
    let error = await #expect(throws: OpenAIPError.self) {
      try await client(stub).record(Obstacle.self, id: "x")
    }

    guard case let .HTTPError(status, _) = error else {
      Issue.record("Unexpected error \(String(describing: error))")
      return
    }
    #expect(status == 502)
  }
}
