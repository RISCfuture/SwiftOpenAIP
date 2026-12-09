public import Foundation

/**
 The records of any number of OpenAIP layers and countries, read from export files or Core
 API responses.

 Read a directory of exports with ``init(directory:errorCallback:)``, or add files one at a
 time with ``read(url:layer:errorCallback:)``. Records are appended in the order they are read.
 */
public struct OpenAIPDataset: Sendable, Codable {

  /// The airports read.
  public private(set) var airports = [Airport]()

  /// The airspaces read.
  public private(set) var airspaces = [Airspace]()

  /// The navaids read.
  public private(set) var navaids = [Navaid]()

  /// The reporting points read.
  public private(set) var reportingPoints = [ReportingPoint]()

  /// The obstacles read.
  public private(set) var obstacles = [Obstacle]()

  /// The thermal hotspots read.
  public private(set) var hotspots = [Hotspot]()

  /// The hang gliding sites read.
  public private(set) var hangGlidingSites = [HangGlidingSite]()

  /// The RC airfields read.
  public private(set) var RCAirfields = [RCAirfield]()

  /// The airspaces around RC airfields read.
  public private(set) var RCAirfieldAirspaces = [Airspace]()

  /// The special rules areas read.
  public private(set) var specialRulesAreas = [SpecialRulesArea]()

  /// The airspaces of special rules areas read.
  public private(set) var specialRulesAreaAirspaces = [Airspace]()

  /// Creates an empty data set.
  public init() {}

  /**
   Reads every export file in a directory.

   Files named `{country}_{layer}.json` for one of the ``Layer`` suffixes are read; other
   files are ignored.

   - Parameters:
     - directory: The directory holding the export files.
     - errorCallback: Called for each record that can't be read in full. The record is
       skipped or the affected value omitted, and reading continues.
   - Throws: ``OpenAIPError`` if the directory or one of its export files can't be read.
   */
  public init(
    directory: URL,
    errorCallback: ((any Error) -> Void)? = nil
  ) throws(OpenAIPError) {
    let files: [URL]
    do {
      files = try FileManager.default.contentsOfDirectory(
        at: directory,
        includingPropertiesForKeys: nil
      )
    } catch {
      throw .fileNotFound(directory)
    }
    let exports = files.compactMap { url in
      Layer(exportFilename: url.lastPathComponent).map { (url, $0) }
    }
    for (url, layer) in exports.sorted(by: { $0.0.lastPathComponent < $1.0.lastPathComponent }) {
      try read(url: url, layer: layer, errorCallback: errorCallback)
    }
  }

  /// Reads airspaces from a layer other than ``Layer/airspaces``, reporting problems as
  /// belonging to `layer`.
  private static func airspaces(
    from data: Data,
    layer: Layer,
    errorCallback: ((any Error) -> Void)?
  ) throws(OpenAIPError) -> [Airspace] {
    try Airspace.page(from: data, allowingArray: true, layer: layer, errorCallback: errorCallback)
      .items
  }

  /**
   Reads an export file, adding its records.

   - Parameters:
     - url: The export file.
     - layer: The layer the file holds. If `nil`, it is told from the filename's suffix, as
       in `ch_apt.json`.
     - errorCallback: Called for each record that can't be read in full. The record is
       skipped or the affected value omitted, and reading continues.
   - Throws: ``OpenAIPError/unknownLayer(filename:)`` if `layer` is `nil` and the filename
     has no layer suffix, ``OpenAIPError/fileNotFound(_:)`` if the file can't be read, or
     ``OpenAIPError/malformedJSON(reason:)`` if it isn't an array or page of records.
   */
  public mutating func read(
    url: URL,
    layer: Layer? = nil,
    errorCallback: ((any Error) -> Void)? = nil
  ) throws(OpenAIPError) {
    guard let layer = layer ?? Layer(exportFilename: url.lastPathComponent) else {
      throw .unknownLayer(filename: url.lastPathComponent)
    }
    try read(data: RecordFile.contents(of: url), layer: layer, errorCallback: errorCallback)
  }

  /**
   Reads the records of one layer from an export file or Core API response, adding them.

   - Parameters:
     - data: A JSON array of records, as in an export file, or a page of records, as the
       Core API returns.
     - layer: The layer the data holds.
     - errorCallback: Called for each record that can't be read in full. The record is
       skipped or the affected value omitted, and reading continues.
   - Throws: ``OpenAIPError/malformedJSON(reason:)`` if the data isn't an array or page of
     records.
   */
  public mutating func read(
    data: Data,
    layer: Layer,
    errorCallback: ((any Error) -> Void)? = nil
  ) throws(OpenAIPError) {
    switch layer {
      case .airports:
        airports += try Airport.records(from: data, errorCallback: errorCallback)
      case .airspaces:
        airspaces += try Airspace.records(from: data, errorCallback: errorCallback)
      case .navaids:
        navaids += try Navaid.records(from: data, errorCallback: errorCallback)
      case .reportingPoints:
        reportingPoints += try ReportingPoint.records(from: data, errorCallback: errorCallback)
      case .obstacles:
        obstacles += try Obstacle.records(from: data, errorCallback: errorCallback)
      case .hotspots:
        hotspots += try Hotspot.records(from: data, errorCallback: errorCallback)
      case .hangGlidingSites:
        hangGlidingSites += try HangGlidingSite.records(from: data, errorCallback: errorCallback)
      case .RCAirfields:
        RCAirfields += try RCAirfield.records(from: data, errorCallback: errorCallback)
      case .RCAirfieldAirspaces:
        RCAirfieldAirspaces += try Self.airspaces(
          from: data,
          layer: layer,
          errorCallback: errorCallback
        )
      case .specialRulesAreas:
        specialRulesAreas += try SpecialRulesArea.records(from: data, errorCallback: errorCallback)
      case .specialRulesAreaAirspaces:
        specialRulesAreaAirspaces += try Self.airspaces(
          from: data,
          layer: layer,
          errorCallback: errorCallback
        )
    }
  }

  /// Adds the records of another data set after this one's.
  mutating func append(contentsOf other: Self) {
    airports += other.airports
    airspaces += other.airspaces
    navaids += other.navaids
    reportingPoints += other.reportingPoints
    obstacles += other.obstacles
    hotspots += other.hotspots
    hangGlidingSites += other.hangGlidingSites
    RCAirfields += other.RCAirfields
    RCAirfieldAirspaces += other.RCAirfieldAirspaces
    specialRulesAreas += other.specialRulesAreas
    specialRulesAreaAirspaces += other.specialRulesAreaAirspaces
  }

  /**
   The airports a reporting point serves, among those read.

   - Parameter reportingPoint: The reporting point.
   - Returns: The airports in ``ReportingPoint/airportIDs`` that are in the data set, in the
     order they were read.
   */
  public func airports(for reportingPoint: ReportingPoint) -> [Airport] {
    let ids = Set(reportingPoint.airportIDs)
    return airports.filter { ids.contains($0.id) }
  }
}
