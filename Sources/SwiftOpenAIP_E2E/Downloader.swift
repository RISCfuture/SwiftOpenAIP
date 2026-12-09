import Foundation
import SwiftOpenAIP

/// Fetches export files into a working directory, reusing any already there.
struct Downloader: Sendable {
  private static let maximumConcurrentDownloads = 8

  /// Where export files are kept.
  let directory: URL

  private let exports = ExportDownloader()

  /// Downloads every file not yet in the working directory, a few at a time, capturing each
  /// failure instead of throwing it.
  func inputs(for files: [ExportFile]) async -> [Input] {
    await withTaskGroup(of: Input.self) { group in
      var remaining = files[...]
      func startNext() {
        guard let file = remaining.popFirst() else { return }
        group.addTask { await input(for: file) }
      }
      for _ in 0..<Self.maximumConcurrentDownloads { startNext() }
      var inputs = [Input]()
      while let input = await group.next() {
        inputs.append(input)
        startNext()
      }
      return inputs.sorted { $0.name < $1.name }
    }
  }

  private func input(for file: ExportFile) async -> Input {
    let name = file.url.deletingPathExtension().lastPathComponent
    do {
      return Input(
        name: name,
        layer: file.layer,
        url: file.url,
        file: .success(try await local(file))
      )
    } catch {
      return Input(name: name, layer: file.layer, url: file.url, file: .failure(error))
    }
  }

  /// The local copy of an export file, downloaded if it isn't there yet.
  private func local(_ file: ExportFile) async throws -> URL {
    let destination = directory.appending(path: file.id)
    if FileManager.default.fileExists(atPath: destination.path(percentEncoded: false)) {
      return destination
    }
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    try await exports.data(of: file).write(to: destination, options: .atomic)
    return destination
  }
}

/// An export to read: a local file, or what downloading a listed export produced.
struct Input: Sendable {

  /// The export's name, such as `ch_apt`.
  let name: String

  /// The layer the export holds, or `nil` to tell it from the file's name.
  let layer: Layer?

  /// Where the export was published, for a downloaded one.
  let url: URL?

  let file: Result<URL, any Error>
}
