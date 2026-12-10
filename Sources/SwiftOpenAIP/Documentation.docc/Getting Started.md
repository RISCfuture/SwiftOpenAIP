# Getting Started

Read OpenAIP data and work with its airports, airspaces, and other records.

## Overview

Add SwiftOpenAIP to your package's dependencies:

```swift
dependencies: [
  .package(url: "https://github.com/RISCfuture/SwiftOpenAIP", from: "1.0.0")
]
```

and to the dependencies of the target that uses it:

```swift
.target(name: "YourTarget", dependencies: ["SwiftOpenAIP"])
```

### Downloading Exports

OpenAIP publishes a JSON export of every country and layer each day, and reading them needs no
API key. ``ExportDownloader`` lists the exports and downloads the ones you ask for into an
``OpenAIPDataset``:

```swift
import SwiftOpenAIP

let downloader = ExportDownloader()
let dataset = try await downloader.dataset(
  countries: [Locale.Region("CH"), Locale.Region("LI")],
  layers: [.airports, .airspaces]
) { error in
  print("Skipped: \(error.localizedDescription)")
}
```

Leave out `countries` to download every country. The worldwide airport export alone is tens of
megabytes, so consider downloading only what you need, or saving the exports and reading them
again later.

To download only the exports that have changed, list them with ``ExportDownloader/files()``,
compare each file's ``ExportFile/entityTag`` with the one you saved, and fetch the changed ones
with ``ExportDownloader/data(of:)``. OpenAIP rewrites every export each day, so
``ExportFile/lastModified`` changes even when a file's contents don't.

### Reading Export Files

An export you have already downloaded is read with ``OpenAIPDataset/read(url:layer:errorCallback:)``.
The layer is told from the filename's suffix, as in `ch_apt.json`:

```swift
var dataset = OpenAIPDataset()
try dataset.read(url: URL(filePath: "ch_apt.json"))
try dataset.read(url: URL(filePath: "ch_asp.json"))
```

``OpenAIPDataset/init(directory:errorCallback:)`` reads every export in a directory. To read
one layer into its own type, use the `records(from:errorCallback:)` method of its record type:

```swift
let airports = try Airport.records(from: URL(filePath: "ch_apt.json"))
```

A file that can't be read at all throws an ``OpenAIPError``. A record that can't be read in
full is passed to the error callback and skipped, or read without the value at fault; reading
continues either way:

```swift
var problems = [any Error]()
let dataset = try OpenAIPDataset(directory: exportsDirectory) { problems.append($0) }
```

### Airports and Runways

``OpenAIPDataset/airports`` holds each ``Airport`` with its ``Runway``s. Lengths, elevations,
and angles are `Measurement`s, so convert them to the unit you need:

```swift
guard let zurich = dataset.airports.first(where: { $0.ICAOCode == "LSZH" }) else { return }
for runway in zurich.runways {
  let length = runway.length?.converted(to: .feet).formatted() ?? "–"
  print(runway.designator, length, runway.surface.mainComposite.map(String.init(describing:)) ?? "–")
}
```

### Airspaces

An ``Airspace`` has a ``Airspace/boundary``, and an upper and lower ``VerticalLimit``. Switch over
the limit to see what it is measured from:

```swift
for airspace in dataset.airspaces {
  switch airspace.upperLimit {
    case .flightLevel(let level): print(airspace.name, "to FL\(level)")
    case .altitude(let altitude): print(airspace.name, "to", altitude.formatted(), "MSL")
    case .height(let height): print(airspace.name, "to", height.formatted(), "AGL")
    case .ground, nil: break
  }
}
```

### Using the Core API

``CoreAPIClient`` queries the Core API for records that match a filter. It needs an API key,
which you can get from your OpenAIP account:

```swift
let client = CoreAPIClient(apiKey: apiKey)
var filter = AirportFilter()
filter.common.country = Locale.Region("CH")
filter.trafficTypes = [.IFR]
let airports = try await client.records(Airport.self, filter: filter)
```

See <doc:Working-with-OpenAIP-Data> for how the data is read and what the errors mean.

### Storing What You Read

Every model type is `Codable`. Large data sets take a moment to read, so you may want to read one
once, keep the records you need, and store them:

```swift
let data = try JSONEncoder().encode(dataset.airports.filter { !$0.isPrivate })
```
