import Foundation

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif
#if canImport(AsyncHTTPClient)
  import AsyncHTTPClient
  import NIOCore
  import NIOHTTP1
#endif

/// Performs GET requests, mapping every failure to an ``OpenAIPError``.
struct HTTPFetcher: Sendable {
  private static let successStatuses = 200..<300

  #if canImport(AsyncHTTPClient)
    private static let timeout = TimeAmount.minutes(5)
    private static let maximumBodyBytes = 1 << 30

    /// AsyncHTTPClient, which passes a body through unchanged when its `Content-Encoding` is
    /// one it doesn't know, such as the `utf-8` OpenAIP's export host sends. The URLSession of
    /// FoundationNetworking rejects such a response.
    static let platformDefault = Self(transport: .asyncHTTPClient)
  #else
    static let platformDefault = Self(transport: .session(.shared))
  #endif

  let transport: Transport

  init(session: URLSession) {
    transport = .session(session)
  }

  private init(transport: Transport) {
    self.transport = transport
  }

  private static func response(
    from url: URL,
    headers: [String: String],
    session: URLSession
  ) async throws(OpenAIPError) -> (status: Int, body: Data) {
    var request = URLRequest(url: url)
    for (name, value) in headers { request.setValue(value, forHTTPHeaderField: name) }
    let data: Data
    let response: URLResponse
    do {
      (data, response) = try await session.data(
        for: request,
        delegate: RedirectGuard(protectedHeaders: Array(headers.keys))
      )
    } catch {
      throw .connectionFailed(url: url, reason: error.localizedDescription)
    }
    guard let status = (response as? HTTPURLResponse)?.statusCode else {
      throw .connectionFailed(
        url: url,
        reason: String(localized: "The response was not HTTP.", bundle: .module)
      )
    }
    return (status, data)
  }

  #if canImport(AsyncHTTPClient)
    private static func response(
      from url: URL,
      headers: [String: String]
    ) async throws(OpenAIPError) -> (status: Int, body: Data) {
      var request = HTTPClientRequest(url: url.absoluteString)
      for (name, value) in headers { request.headers.add(name: name, value: value) }
      do {
        let response = try await HTTPClient.shared.execute(request, timeout: timeout)
        let body = try await response.body.collect(upTo: maximumBodyBytes)
        return (Int(response.status.code), Data(body.readableBytesView))
      } catch {
        throw .connectionFailed(url: url, reason: String(describing: error))
      }
    }
  #endif

  /**
   The response body of a successful request.

   - Parameters:
     - url: The URL to request.
     - headers: Header fields to send.
     - interpretError: Turns the body of an error response into an error; if it returns
       `nil`, ``OpenAIPError/HTTPError(status:url:)`` is thrown.
   */
  func data(
    from url: URL,
    headers: [String: String] = [:],
    interpretError: (Int, Data) -> OpenAIPError? = { _, _ in nil }
  ) async throws(OpenAIPError) -> Data {
    let (status, data) =
      switch transport {
        case .session(let session):
          try await Self.response(from: url, headers: headers, session: session)
        #if canImport(AsyncHTTPClient)
          case .asyncHTTPClient:
            try await Self.response(from: url, headers: headers)
        #endif
      }
    guard Self.successStatuses.contains(status) else {
      throw interpretError(status, data) ?? .HTTPError(status: status, url: url)
    }
    return data
  }

  /// How requests are sent.
  enum Transport: Sendable {
    case session(URLSession)
    #if canImport(AsyncHTTPClient)
      case asyncHTTPClient
    #endif
  }
}

/// Drops the header fields a request was given when a redirect leads to another origin, so a
/// credential such as an API key is sent only to the server it was meant for.
final class RedirectGuard: NSObject, URLSessionTaskDelegate, Sendable {
  private let protectedHeaders: [String]

  init(protectedHeaders: [String]) {
    self.protectedHeaders = protectedHeaders
  }

  private static func sameOrigin(_ first: URL, _ second: URL) -> Bool {
    first.scheme?.lowercased() == second.scheme?.lowercased()
      && first.host?.lowercased() == second.host?.lowercased() && first.port == second.port
  }

  func urlSession(
    _: URLSession,
    task: URLSessionTask,
    willPerformHTTPRedirection _: HTTPURLResponse,
    newRequest request: URLRequest,
    completionHandler: @escaping @Sendable (URLRequest?) -> Void
  ) {
    completionHandler(redirect(request, from: task.originalRequest?.url))
  }

  /// The request to follow a redirect with: `request` itself when it stays on `origin`,
  /// otherwise `request` without the protected header fields.
  func redirect(_ request: URLRequest, from origin: URL?) -> URLRequest {
    guard let origin, let target = request.url, Self.sameOrigin(origin, target) else {
      var request = request
      for name in protectedHeaders { request.setValue(nil, forHTTPHeaderField: name) }
      return request
    }
    return request
  }
}

extension [URLQueryItem] {
  /// RFC 3986's unreserved characters, which are ASCII only.
  private static let unreserved = CharacterSet(
    charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
  )

  /// The items as a query string in which every character but the unreserved ones is
  /// percent-encoded, so that `+` and `&` in a value are not misread by the server.
  var percentEncodedQuery: String {
    map { item in
      let name = Self.encode(item.name)
      return item.value.map { name + "=" + Self.encode($0) } ?? name
    }
    .joined(separator: "&")
  }

  private static func encode(_ text: String) -> String {
    text.addingPercentEncoding(withAllowedCharacters: unreserved) ?? text
  }
}
