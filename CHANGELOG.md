# Change Log

## [1.0.0] - 2026-12-09

Initial release.

Reads every OpenAIP layer -- airports, airspaces, navaids, reporting points, obstacles,
hotspots, hang gliding sites, RC airfields, special rules areas, and the airspaces around RC
airfields and of special rules areas -- from OpenAIP's daily JSON exports and from
its Core API, into one domain-restricted model. Records that can't be read in full are
reported through an error callback.

- `OpenAIPDataset` reads export files, directories of exports, and API pages, and infers the
  layer from a filename such as `ch_apt.json`. It throws `OpenAIPError` for a missing file or
  a body that is not a list of records
- `ExportDownloader` lists OpenAIP's export bucket and downloads the exports of any countries
  and layers, with bounded concurrency. On Linux it downloads with AsyncHTTPClient, because the
  export host sends a `Content-Encoding` FoundationNetworking rejects
- `ExportFile` describes each listed export, with the bucket's entity tag, which tells whether an
  export's contents have changed where `lastModified` can't: OpenAIP rewrites every export daily
- `CoreAPIClient` fetches records by identifier, pages, or every page, with a typed filter for
  each layer, and downloads record images
- Downloads and Core API responses are read off the caller's actor
- Records are `Codable`, `Hashable`, `Identifiable`, and `Sendable`. Lengths, angles,
  frequencies, and masses are `Measurement`s, positions are `Location`s, and countries are
  `Locale.Region`s
- Coded values are enums with `Int` raw values equal to OpenAIP's codes. A code outside the
  code list is reported as `OpenAIPRecordError.invalidValue`, never mapped to a default
- `VerticalLimit` combines OpenAIP's value, unit, and reference datum into ground, height,
  altitude, or flight level. A unit and datum that contradict each other are reported
- `OperatingHours` covers each shape of OpenAIP's hours of operation, including H24, sunrise
  and sunset, and by NOTAM
- Pavement classification numbers, DME channels, transponder codes, navaid identifiers, and
  country codes are parsed and validated, and malformed values are reported
- An element of a list that can't be decoded is reported as `OpenAIPRecordError.undecodable`
  without dropping its neighbours
- Special rules areas, which have no published schema, are read from the fields and codes in
  OpenAIP's live data and Core API documentation
- DocC documentation, with articles on getting started and on how the data is read
- `SwiftOpenAIP_E2E` downloads every country's exports, or reads local files, and writes a
  JSON report of record counts and grouped record errors that can be compared with an earlier
  run's. With `--api` it checks the Core API against the exports
