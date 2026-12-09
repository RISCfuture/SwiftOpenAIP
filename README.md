# SwiftOpenAIP: OpenAIP aviation data library for Swift

[![CI](https://github.com/RISCfuture/SwiftOpenAIP/actions/workflows/ci.yml/badge.svg)](https://github.com/RISCfuture/SwiftOpenAIP/actions/workflows/ci.yml)
[![Documentation](https://github.com/RISCfuture/SwiftOpenAIP/actions/workflows/doc.yml/badge.svg)](https://riscfuture.github.io/SwiftOpenAIP/)
[![Swift 6.4+](https://img.shields.io/badge/Swift-6.4+-orange.svg)](https://swift.org)
[![Platforms](https://img.shields.io/badge/Platforms-macOS%2027+%20|%20iOS%2027+%20|%20tvOS%2027+%20|%20watchOS%2027+%20|%20visionOS%2027+%20|%20Linux-blue.svg)](https://swift.org)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

SwiftOpenAIP is a Swift library that reads the aeronautical data in
[OpenAIP](https://www.openaip.net), the crowd-sourced worldwide aviation database. It reads
OpenAIP's daily JSON exports, which need no API key, and queries its Core API, into one model
made of structs and enums that are easy to use and take advantage of common Swift paradigms:
lengths, angles, frequencies, and masses are `Measurement`s, positions are `Location`s, and every
type is `Codable`, so a data set can be read once and stored with the `Coder` of your choice.

The design goal of SwiftOpenAIP is _domain-restricted data as much as possible_. Wherever
possible, SwiftOpenAIP avoids representing data as open-ended types such as strings. Instead,
enums and other types with small domains are preferred. A code that is not in OpenAIP's code
lists is reported through the error callback rather than accepted. This has maintainability
implications -- as the upstream data changes, SwiftOpenAIP is more likely to report errors and
need work to keep up -- but it also results in a library that's more in harmony with the design
goals of the Swift language itself (type safety, compile-time checks, etc.), and one that tells
you when a data set contains something your code was never written to handle.

## What records can I parse with this?

Every OpenAIP layer:

- Airports, with their runways (surfaces, pavement classification numbers, declared distances,
  thresholds, lighting, and instrument approach aids), frequencies, services, and hours
- Airspaces, with their boundaries, vertical limits, frequencies, transponder settings, and hours
- Navaids, with their frequencies, DME channels, and ranges
- Reporting points
- Obstacles
- Hotspots, where thermals form
- Hang gliding sites
- RC airfields, where radio-controlled aircraft fly, and the airspaces around them
- Special rules areas, such as nature reserves where off-airport landings are prohibited, and
  their airspaces

## Installation

SwiftOpenAIP is a Swift Package Manager project. To use SwiftOpenAIP, add this project to your
`Package.swift` file:

```swift
dependencies: [
    .package(url: "https://github.com/RISCfuture/SwiftOpenAIP", from: "1.0.0")
]
```

Then add it to your target:

```swift
.target(
    name: "YourTarget",
    dependencies: ["SwiftOpenAIP"]
)
```

SwiftOpenAIP requires Swift 6.4 or later, and runs on macOS 27, iOS 27, watchOS 27, tvOS 27, and
visionOS 27 or later, and on Linux. On Linux it downloads exports with
[AsyncHTTPClient](https://github.com/swift-server/async-http-client), because the export host
labels its files with a `Content-Encoding` that FoundationNetworking's `URLSession` rejects.

## Usage

Download exports with `ExportDownloader`. Leave out `countries` to download every country, and
`layers` to download every layer:

```swift
import SwiftOpenAIP

let dataset = try await ExportDownloader().dataset(
    countries: [Locale.Region("CH")],
    layers: [.airports, .airspaces]
) { error in
    print("Skipped: \(error.localizedDescription)")
}
```

or read exports you have already downloaded, with the layer taken from the file's name:

```swift
var dataset = OpenAIPDataset()
try dataset.read(url: URL(filePath: "ch_apt.json"))
```

A file that can't be read at all throws an `OpenAIPError`. A record that can't be read in full
is passed to the error callback as an `OpenAIPRecordError`, and is skipped or read without the
value at fault; reading continues either way.

Airports are in `airports`, each with its runways:

```swift
for airport in dataset.airports {
    for runway in airport.runways {
        print(airport.ICAOCode ?? airport.name, runway.designator, runway.declaredDistances.TORA ?? "–")
    }
}
```

and an airspace's limits say what they are measured from:

```swift
for airspace in dataset.airspaces {
    if case .flightLevel(let level) = airspace.upperLimit {
        print(airspace.name, "extends to FL\(level)")
    }
}
```

`CoreAPIClient` queries OpenAIP's Core API for the records that match a filter. It needs an API
key from your OpenAIP account:

```swift
let client = CoreAPIClient(apiKey: apiKey)
var filter = AirportFilter()
filter.common.country = Locale.Region("CH")
let airports = try await client.records(Airport.self, filter: filter)
```

Every model type is `Codable`, so you can keep just the records you need and store them:

```swift
let data = try JSONEncoder().encode(dataset.airports.filter { !$0.isPrivate })
```

See the documentation for how the data is read: how vertical limits are combined from OpenAIP's
unit and datum, what each hours-of-operation shape means, and which values are reported as
errors.

## Documentation

Online API documentation and articles are available at
<https://riscfuture.github.io/SwiftOpenAIP/documentation/swiftopenaip/>

DocC documentation is available, including articles and API documentation. For Xcode
documentation, you can run

```sh
swift package generate-documentation --target SwiftOpenAIP
```

to generate a docarchive at `.build/plugins/Swift-DocC/outputs/SwiftOpenAIP.doccarchive`. You can
open this docarchive file in Xcode for browseable API documentation. Or, within Xcode, open the
SwiftOpenAIP package in Xcode and choose **Build Documentation** from the **Product** menu.

## Tests

Testing is done using Swift Testing:

```sh
swift test
```

The test fixtures are trimmed from OpenAIP's exports, and edge cases are covered by small
records written in the tests themselves.

A `SwiftOpenAIP_E2E` target is also available to do an end-to-end test against real data.
Without arguments, it lists OpenAIP's export bucket, downloads every country's exports of every
layer into `.SwiftOpenAIP_TestData/`, and parses them, summarizing what it read and grouping the
record errors by layer, field, and code:

```sh
swift run -c release SwiftOpenAIP_E2E
swift run -c release SwiftOpenAIP_E2E --country ch --country li --layer apt
```

It also parses files you have already downloaded:

```sh
swift run -c release SwiftOpenAIP_E2E ch_apt.json ch_asp.json
```

`--report` writes the run as JSON, and `--baseline` compares it with an earlier report; the run
fails when an export can't be read or holds no records, or when a record error appears that the
baseline didn't have. The Data Watch workflow uses these every week to check the live exports
and to file an issue when they start using a code SwiftOpenAIP doesn't know.

`--api` instead checks the Core API against the exports, using the API key in the
`OPENAIP_API_KEY` environment variable. For each layer it reads a page of up to 100 of one
country's records, fetches the first again by its identifier, and compares each with the
export, allowing for records edited since and for the boundaries that exports simplify. With
`--baseline`, record errors that the baseline report already has don't fail the run:

```sh
OPENAIP_API_KEY=... swift run -c release SwiftOpenAIP_E2E --api --country ch \
  --baseline .SwiftOpenAIP_TestData/report.json
```

A run over every country and layer, as of 9 December 2026, read 46,861 airports, 34,970
airspaces, 5,141 navaids, 6,185 reporting points, 66,710 obstacles, 755 hotspots, 3,512 hang
gliding sites, 2,053 RC airfields and as many RC airfield airspaces, and 8,420 special rules
areas and as many special rules area airspaces in about 25 seconds. It reported 19 record
errors, all from bad upstream data, such as a navaid whose identifier includes its frequency,
or an airspace limit given as a flight level above mean sea level.

## OpenAIP Attribution

The data SwiftOpenAIP reads is published by [OpenAIP](https://www.openaip.net) under the
[CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/) license: you must credit
OpenAIP, and you may not use the data commercially. The test fixtures are trimmed from that
data and carry the same license. SwiftOpenAIP is not affiliated with OpenAIP, and its data is not
for navigation.

## License

SwiftOpenAIP's code is available under the MIT license. See the LICENSE file for details. The
OpenAIP data it reads has its own license, as above.
