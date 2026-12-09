# ``SwiftOpenAIP``

Read airports, airspaces, navaids, and other aeronautical data from OpenAIP.

## Overview

SwiftOpenAIP reads data from [OpenAIP](https://www.openaip.net), the crowd-sourced worldwide
aviation database, into a model made of structs and enums that are easy to use and take
advantage of common Swift paradigms. It reads every OpenAIP layer:

- ``Airport`` records, with their ``Runway``s, frequencies, and services
- ``Airspace`` records, with their boundaries, vertical limits, and frequencies
- ``Navaid`` records
- ``ReportingPoint`` records
- ``Obstacle`` records
- ``Hotspot`` records, where thermals form
- ``HangGlidingSite`` records
- ``RCAirfield`` records, where radio-controlled aircraft fly, and the airspaces around them
- ``SpecialRulesArea`` records, such as nature reserves where off-airport landings are
  prohibited, and their airspaces

Records come from OpenAIP's daily exports, which need no API key, or from its Core API. Lengths,
angles, frequencies, and masses are `Measurement`s, positions are ``Location``s, and every type
is `Codable`, so data can be read once and stored with the encoder of your choice.

```swift
let dataset = try await ExportDownloader().dataset(
  countries: [Locale.Region("CH")],
  layers: [.airports]
) { error in
  print("Skipped: \(error.localizedDescription)")
}
for airport in dataset.airports {
  print(airport.ICAOCode ?? airport.name, airport.runways.count)
}
```

The design goal of SwiftOpenAIP is _domain-restricted data as much as possible_. Wherever it
can, SwiftOpenAIP represents data with enums and measurements rather than open-ended strings
and numbers. A code that is not in OpenAIP's published code lists is reported through the error
callback rather than accepted, so as the upstream data changes, SwiftOpenAIP tells you about it
instead of quietly passing along values your code was never written to handle.

OpenAIP's data is licensed under CC BY-NC 4.0, which requires attribution and forbids commercial
use. See <doc:Working-with-OpenAIP-Data>.

## Topics

### Essentials

- <doc:Getting-Started>
- <doc:Working-with-OpenAIP-Data>
- ``OpenAIPDataset``
- ``OpenAIPRecord``
- ``RecordParser``
- ``Layer``

### Getting Data

- ``ExportDownloader``
- ``ExportFile``
- ``CoreAPIClient``
- ``Page``

### Filtering Core API Queries

- ``RecordFilter``
- ``CommonFilter``
- ``AirportFilter``
- ``AirspaceFilter``
- ``NavaidFilter``
- ``ReportingPointFilter``
- ``ObstacleFilter``
- ``HotspotFilter``
- ``HangGlidingSiteFilter``
- ``RCAirfieldFilter``
- ``RCAirfieldAirspaceFilter``
- ``SpecialRulesAreaFilter``
- ``SpecialRulesAreaAirspaceFilter``

### Airports

- ``Airport``
- ``AirportType``
- ``Airport/TrafficType``
- ``Airport/TelephoneService``
- ``Airport/Frequency``
- ``Airport/Frequency/FrequencyType``
- ``Airport/Services``
- ``Airport/FuelType``
- ``Airport/ChargingStation``
- ``Airport/GliderTowing``
- ``Airport/HandlingFacility``
- ``Airport/PassengerFacility``

### Runways

- ``Runway``
- ``Runway/Operations``
- ``Runway/TurnDirection``
- ``Runway/AircraftType``
- ``Runway/LightingSystem``
- ``Runway/VisualApproachAid``
- ``Runway/DeclaredDistances``
- ``Runway/Surface``
- ``Runway/Surface/Composition``
- ``Runway/Surface/Condition``
- ``Runway/PCN``
- ``Runway/PCN/PavementType``
- ``Runway/PCN/SubgradeStrength``
- ``Runway/PCN/TirePressure``
- ``Runway/PCN/Evaluation``
- ``Runway/InstrumentApproachAid``
- ``Runway/InstrumentApproachAid/AidType``

### Airspaces

- ``Airspace``
- ``AirspaceType``
- ``ICAOClass``
- ``Airspace/Activity``
- ``Airspace/Frequency``
- ``Airspace/TransponderSetting``
- ``VerticalLimit``

### Special Rules Areas

- ``SpecialRulesArea``
- ``SpecialRulesAreaType``

### Navaids and Reporting Points

- ``Navaid``
- ``NavaidType``
- ``DMEChannel``
- ``DMEChannel/Band``
- ``ReportingPoint``

### Obstacles

- ``Obstacle``
- ``ObstacleType``

### Soaring and Model Aircraft

- ``Hotspot``
- ``HotspotType``
- ``Hotspot/Reliability``
- ``Hotspot/Occurrence``
- ``Hotspot/Category``
- ``Hotspot/PartOfDay``
- ``HangGlidingSite``
- ``HangGlidingSiteType``
- ``HangGlidingSite/Category``
- ``HangGlidingSite/Access``
- ``CompassPoint``
- ``RCAirfield``

### Hours of Operation

- ``OperatingHours``
- ``DailyHours``
- ``DailyHours/Period``
- ``Weekday``
- ``TimeOfDay``

### Positions and Media

- ``Location``
- ``Polygon``
- ``Image``

### Errors

- ``OpenAIPError``
- ``OpenAIPRecordError``
