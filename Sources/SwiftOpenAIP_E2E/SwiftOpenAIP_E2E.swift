import ArgumentParser
import Foundation
import SwiftOpenAIP

/// Reads OpenAIP exports and reports what was parsed, as an end-to-end check.
@main
struct SwiftOpenAIP_E2E: AsyncParsableCommand {
  static let configuration = CommandConfiguration(
    commandName: "SwiftOpenAIP_E2E",
    abstract: "Parse OpenAIP exports and summarize the result.",
    discussion: """
      With files, parses each of them. Without, lists OpenAIP's export bucket and downloads every \
      country's exports of every layer into a directory for the day, reusing any already there, \
      and parses those.

      Record errors are grouped by layer, field, and code, and the run fails when an export cannot \
      be read or holds no records, or when an error group is not in the baseline report (every \
      group, without a baseline).

      With --api, checks the Core API instead, using the API key in the \(apiKeyVariable) \
      environment variable. Record errors fail the run unless the baseline report has their group.
      """
  )

  private static let apiKeyVariable = "OPENAIP_API_KEY"
  private static let defaultAPICountry = "CH"

  private static var apiKey: String? {
    ProcessInfo.processInfo.environment[apiKeyVariable].flatMap { $0.isEmpty ? nil : $0 }
  }

  @Argument(
    help: "Export files to parse, named like ch_apt.json.",
    transform: { URL(fileURLWithPath: $0) }
  )
  var files: [URL] = []

  @Option(
    name: .customLong("country"),
    help: """
      A country to read, as an ISO 3166-1 alpha-2 code such as ch. Repeat for several; every \
      country by default. With --api, the one country checked (ch by default).
      """
  )
  var countryFilters: [String] = []

  @Option(
    name: .customLong("layer"),
    help: """
      A layer to read: \(Layer.allCases.map(\.rawValue).joined(separator: ", ")). Repeat for \
      several; every layer by default.
      """,
    transform: { name in
      guard let layer = Layer(rawValue: name) else {
        throw ValidationError("‘\(name)’ is not a layer.")
      }
      return layer
    }
  )
  var layerFilters: [Layer] = []

  @Option(
    help: "Where downloaded exports are kept, in a directory for each day.",
    transform: { URL(fileURLWithPath: $0, isDirectory: true) }
  )
  var workingDirectory = URL(fileURLWithPath: ".SwiftOpenAIP_TestData", isDirectory: true)

  @Option(
    help: "Write a JSON report of the run to this path.",
    transform: { URL(fileURLWithPath: $0) }
  )
  var report: URL?

  @Option(
    help: "An earlier run’s JSON report to compare error groups and counts against.",
    transform: { URL(fileURLWithPath: $0) }
  )
  var baseline: URL?

  @Flag(help: "Check the Core API against the exports instead of parsing every export.")
  var api = false

  private var selectedLayers: [Layer] {
    layerFilters.isEmpty ? Layer.allCases : Layer.allCases.filter(layerFilters.contains)
  }

  private var today: String { Date.now.formatted(.iso8601.year().month().day()) }

  static func describe(_ error: any Error) -> String {
    [error.localizedDescription, (error as? any LocalizedError)?.failureReason]
      .compactMap(\.self)
      .joined(separator: " ")
  }

  private static func region(_ code: String) -> Locale.Region? {
    let region = Locale.Region(code.uppercased())
    return region.isISORegion || region.identifier == "XK" ? region : nil
  }

  func validate() throws {
    if !files.isEmpty, !countryFilters.isEmpty || !layerFilters.isEmpty {
      throw ValidationError("--country and --layer select exports, which are not read with files.")
    }
    for country in countryFilters where Self.region(country) == nil {
      throw ValidationError("‘\(country)’ is not an ISO 3166-1 alpha-2 country code.")
    }
    if api { try validateAPI() }
  }

  private func validateAPI() throws {
    guard files.isEmpty, report == nil else {
      throw ValidationError("--api cannot be combined with files or --report.")
    }
    guard countryFilters.count <= 1 else {
      throw ValidationError("--api checks a single --country.")
    }
    guard Self.apiKey != nil else {
      throw ValidationError(
        "--api needs an OpenAIP API key in the \(Self.apiKeyVariable) environment variable."
      )
    }
  }

  mutating func run() async throws {
    if api {
      try await runAPISmokeTest()
      return
    }

    let inputs = files.isEmpty ? try await downloadExports() : localInputs()
    let collector = ErrorCollector()
    var sources = [String: SourceReport]()
    for input in inputs {
      sources[input.name] = read(input, collector: collector)
    }
    Summary.print(sources)

    let report = RunReport(
      date: today,
      sources: sources,
      errorGroups: collector.groups,
      baseline: try baseline.map { try RunReport.read(from: $0) },
      isSelected: { files.isEmpty ? isSelected(export: $0) : sources[$0] != nil }
    )
    Summary.print(report)
    try self.report.map { try report.write(to: $0) }
    if report.failed { throw ExitCode.failure }
  }

  /// Whether the `--country` and `--layer` filters select the export of the given name, such as
  /// `ch_apt`.
  private func isSelected(export name: String) -> Bool {
    let parts = name.split(separator: "_").map(String.init)
    guard parts.count == 2, let country = Self.region(parts[0]),
      let layer = Layer(rawValue: parts[1])
    else { return false }
    let countries = Set(countryFilters.compactMap(Self.region))
    return selectedLayers.contains(layer) && (countries.isEmpty || countries.contains(country))
  }

  private func runAPISmokeTest() async throws {
    guard let apiKey = Self.apiKey,
      let country = Self.region(countryFilters.first ?? Self.defaultAPICountry)
    else { throw ExitCode.failure }

    let collector = ErrorCollector()
    let test = APISmokeTest(
      client: CoreAPIClient(apiKey: apiKey),
      country: country,
      layers: selectedLayers
    )
    let failures = await test.run(collector: collector)
    let baselineGroups = try baseline.map { try RunReport.read(from: $0).errorGroups }
    let knownKeys = Set((baselineGroups ?? []).map(\.key))
    let newGroups = collector.groups.filter { !knownKeys.contains($0.key) }
    Summary.print(collector.groups, newGroups: baselineGroups.map { _ in newGroups })
    let newErrors =
      baselineGroups == nil ? "record errors were reported" : "record errors not in the baseline"
    let reasons = failures + (newGroups.isEmpty ? [] : [newErrors])
    print(reasons.isEmpty ? "OK" : "FAILED: \(reasons.joined(separator: "; "))")
    if !reasons.isEmpty { throw ExitCode.failure }
  }

  private func localInputs() -> [Input] {
    files.map { file in
      Input(
        name: file.deletingPathExtension().lastPathComponent,
        layer: nil,
        url: nil,
        file: .success(file)
      )
    }
  }

  private func downloadExports() async throws -> [Input] {
    let countries = Set(countryFilters.compactMap(Self.region))
    let layers = Set(selectedLayers)
    let exports = try await ExportDownloader().files().filter {
      layers.contains($0.layer) && (countries.isEmpty || countries.contains($0.country))
    }
    let directory = workingDirectory.appending(path: today)
    return await Downloader(directory: directory).inputs(for: exports)
  }

  private func read(_ input: Input, collector: ErrorCollector) -> SourceReport {
    let file: URL
    switch input.file {
      case .success(let url): file = url
      case .failure(let error):
        return SourceReport(
          url: input.url,
          file: nil,
          layer: input.layer,
          failure: Self.describe(error)
        )
    }

    let layer = input.layer ?? Layer(rawValue: String(input.name.split(separator: "_").last ?? ""))
    let start = Date.now
    var recordErrors = 0
    do {
      var dataset = OpenAIPDataset()
      try dataset.read(url: file, layer: input.layer) { error in
        recordErrors += 1
        collector.record(error, source: input.name)
      }
      return SourceReport(
        url: input.url,
        file: file,
        layer: layer,
        dataset: dataset,
        recordErrors: recordErrors,
        durationSeconds: Date.now.timeIntervalSince(start)
      )
    } catch {
      return SourceReport(url: input.url, file: file, layer: layer, failure: Self.describe(error))
    }
  }
}
