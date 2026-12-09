import Foundation
import Synchronization

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

/// A canned HTTP response.
struct StubResponse: Sendable {
  var status = 200
  var body = Data()

  static func fixture(_ name: String, status: Int = 200) throws -> Self {
    Self(status: status, body: try Data(contentsOf: Fixtures.url(name)))
  }
}

/**
 Answers requests from a closure instead of the network.

 Each ``Stub`` gets its own host, so tests running in parallel don't see each other's
 requests.
 */
class StubURLProtocol: URLProtocol {
  typealias Handler = @Sendable (URLRequest) -> StubResponse

  private static let handlers = Mutex<[String: Handler]>([:])

  override class func canInit(with request: URLRequest) -> Bool {
    request.url?.host?.hasSuffix(Stub.hostSuffix) == true
  }

  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

  override func startLoading() {
    guard let url = request.url, let host = url.host,
      let handler = Self.handlers.withLock({ $0[host] }),
      let client
    else { return }
    let response = handler(request)
    let http = HTTPURLResponse(
      url: url,
      statusCode: response.status,
      httpVersion: "HTTP/1.1",
      headerFields: nil
    )!
    client.urlProtocol(self, didReceive: http, cacheStoragePolicy: .notAllowed)
    client.urlProtocol(self, didLoad: response.body)
    client.urlProtocolDidFinishLoading(self)
  }

  override func stopLoading() {}

  /// A session wired to a handler, the URL its requests go to, and the requests it saw.
  struct Stub: Sendable {
    fileprivate static let hostSuffix = ".stub.test"

    let session: URLSession
    let baseURL: URL
    private let log: Log

    /// The requests received so far, in order.
    var requests: [URLRequest] { log.requests.withLock { $0 } }

    /// Creates a stub, serving `path` of `baseURL` with `respond`.
    init(path: String = "", _ respond: @escaping @Sendable (URLRequest) -> StubResponse) {
      let host = UUID().uuidString.lowercased() + Self.hostSuffix
      let log = Log()
      StubURLProtocol.handlers.withLock {
        $0[host] = { request in
          log.requests.withLock { $0.append(request) }
          return respond(request)
        }
      }
      let configuration = URLSessionConfiguration.ephemeral
      configuration.protocolClasses = [StubURLProtocol.self]
      session = URLSession(configuration: configuration)
      baseURL = URL(string: "https://\(host)\(path)")!
      self.log = log
    }

    private final class Log: Sendable {
      let requests = Mutex<[URLRequest]>([])
    }
  }
}
