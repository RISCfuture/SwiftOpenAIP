import Foundation

/// Reads records off the caller's actor, so that a large file doesn't block it, and hands the
/// problems found back to the caller's actor.
enum ConcurrentParsing {

  /// Reads records with `parse`, reporting through the closure it is given.
  typealias Parse<T> =
    @Sendable (_ report: @escaping (any Error) -> Void) throws(OpenAIPError) -> T

  /**
   Runs `parse` on the global concurrent executor, then passes the problems it reported to
   `errorCallback` in the caller's isolation.

   - Parameters:
     - errorCallback: Receives each problem `parse` reported, in order, once it is done.
     - parse: Reads the records.
   - Returns: What `parse` returned.
   - Throws: What `parse` threw, after the problems reported before it threw are passed on.
   */
  static func parse<T: Sendable>(
    errorCallback: ((any Error) -> Void)?,
    _ parse: Parse<T>
  ) async throws(OpenAIPError) -> T {
    let (result, errors) = await collectingErrorsConcurrently(parse)
    if let errorCallback { errors.forEach(errorCallback) }
    return try result.get()
  }

  /// Runs `parse` and gathers the problems it reports.
  static func collectingErrors<T>(
    _ parse: (_ report: @escaping (any Error) -> Void) throws(OpenAIPError) -> T
  ) -> (result: Result<T, OpenAIPError>, errors: [any Error]) {
    var errors = [any Error]()
    let result = Result { () throws(OpenAIPError) in try parse { errors.append($0) } }
    return (result, errors)
  }

  @concurrent
  private static func collectingErrorsConcurrently<T: Sendable>(
    _ parse: Parse<T>
  ) async -> (result: Result<T, OpenAIPError>, errors: [any Error]) {
    collectingErrors { report throws(OpenAIPError) in try parse(report) }
  }
}
