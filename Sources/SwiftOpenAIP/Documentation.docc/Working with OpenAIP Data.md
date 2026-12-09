# Working with OpenAIP Data

Where OpenAIP data comes from, how it is licensed, and how SwiftOpenAIP reads it.

## Overview

[OpenAIP](https://www.openaip.net) is a crowd-sourced database of aeronautical information.
Because anyone can edit it, its records are of uneven quality. SwiftOpenAIP reads what it can
from each record and tells you about what it can't.

### Sources

OpenAIP offers its records in two ways, and SwiftOpenAIP reads both into the same model.

**Daily exports** are one JSON file per country and layer, named like `ch_apt.json`: a
lowercase ISO 3166-1 country code and a layer suffix. They are refreshed every day, are free to
download, and need no API key. ``ExportDownloader`` lists the bucket that holds them, downloads
the ones you choose, and reads them into an ``OpenAIPDataset``. Files you have saved are read
with ``OpenAIPDataset/read(url:layer:errorCallback:)``. The layer suffixes are the raw values of
``Layer``: `apt`, `asp`, `nav`, `rpp`, `obs`, `hot`, `hgl`, `rca`, `raa`, `sra`, and `sraa`.
Exports round coordinates to five decimal places, about a meter, and give many airspace and
special rules area boundaries with fewer points than the Core API does; otherwise a record
reads the same from both.

**The Core API** answers queries for the records that match a filter, such as the airports of one
country that handle IFR traffic, and for single records by identifier. ``CoreAPIClient`` sends the
key in the `x-openaip-api-key` header. Get a key from your OpenAIP account, and keep it out of
your source code and version control. Each layer has a filter type, such as ``AirportFilter``,
that holds the criteria the API accepts as typed values, along with the shared ``CommonFilter``.
A filter's sets match records with any of their values. Its yes-or-no criteria mostly select
only the records that have a flag, such as ``AirspaceFilter/activatedByNOTAM``, and match every
record when `false`, because the API can't select the records without it. Only
``AirportFilter/requiresPPR`` and ``AirportFilter/isPrivate`` select either way.
SwiftOpenAIP does not expose the API's `fields` parameter, because a record with fields left out
would be missing values that SwiftOpenAIP requires.

The API returns lists in a ``Page`` that says how many pages remain.
``CoreAPIClient/records(_:filter:errorCallback:)`` walks every page for you.

The bucket also holds the airspaces around RC airfields, with the suffix `raa`. They are
airspace records, read into ``OpenAIPDataset/RCAirfieldAirspaces`` and downloaded with
``ExportDownloader/RCAirfieldAirspaces(country:errorCallback:)``; the Core API serves them
from ``CoreAPIClient/RCAirfieldAirspaces(filter:errorCallback:)``, at most 1,000 at a time.
Problems with them are reported as belonging to ``Layer/RCAirfieldAirspaces``. OpenAIP
generates them for each export and separately for the API, so their identifiers differ between
the two, change over time, and can't be looked up.

Special rules areas, with the suffix `sra`, are areas such as nature reserves where special
rules apply to aircraft, stated in their remarks. OpenAIP publishes no JSON Schema for them, so
SwiftOpenAIP reads the fields and type codes found in the live data and the codes listed in the
Core API's documentation. The bucket also holds each area as an airspace, with vertical limits,
under the suffix `sraa`. These are read into ``OpenAIPDataset/specialRulesAreaAirspaces`` and
downloaded with ``ExportDownloader/specialRulesAreaAirspaces(country:errorCallback:)``;
the Core API serves them from
``CoreAPIClient/specialRulesAreaAirspaces(filter:errorCallback:)``, at most 1,000 at a time,
which is fewer than some countries have. Problems with them are reported as belonging to
``Layer/specialRulesAreaAirspaces``. Their identifiers are assigned anew in each export and in
each API response, and do not refer to the ``SpecialRulesArea`` they were made from.

### Licensing and Attribution

OpenAIP's data is licensed under
[Creative Commons Attribution-NonCommercial 4.0 International](https://creativecommons.org/licenses/by-nc/4.0/)
(CC BY-NC 4.0). If your app or product shows or redistributes this data, you must credit
OpenAIP, link to the license, and indicate whether you changed the data. You may not use it
commercially without OpenAIP's agreement. SwiftOpenAIP's own MIT license does not extend to the
data it reads. OpenAIP's data is not for navigation.

### Units

Physical values are `Measurement`s in the unit OpenAIP stores them in, so you can convert them
to whatever you need:

- Lengths, such as runway dimensions, declared distances, and elevations, are `UnitLength`.
- Frequencies are `UnitFrequency`.
- Bearings and magnetic declinations are `UnitAngle`.
- Runway weight limits are `UnitMass`.

Positions are ``Location``s. OpenAIP writes coordinates longitude first, as GeoJSON does, and
SwiftOpenAIP puts them in latitude and longitude properties named for what they hold. An
airspace's ``Airspace/boundary`` is a ``Polygon`` of an outer ring and any holes.

### Vertical Limits

OpenAIP writes a vertical limit as a value, a unit (meters, feet, or flight level), and a
reference datum (ground, mean sea level, or standard pressure). SwiftOpenAIP combines them
into a ``VerticalLimit``:

| Unit | Datum | Result |
|---|---|---|
| ft or m | GND, value 0 | ``VerticalLimit/ground`` |
| ft or m | GND | ``VerticalLimit/height(_:)`` |
| ft or m | MSL | ``VerticalLimit/altitude(_:)`` |
| FL | STD | ``VerticalLimit/flightLevel(_:)`` |

Any other combination contradicts itself, such as a flight level measured from mean sea
level, or feet from standard pressure. Rather than guess which half is wrong, SwiftOpenAIP
reports an ``OpenAIPRecordError/invalidValue(layer:id:field:value:)`` for the limit and leaves it
`nil`. This affects only a handful of airspaces worldwide.

### Hours of Operation

Airports, airspaces, navaids, and RC airfields can carry ``OperatingHours``: a schedule with
an entry for each day, and remarks. Each ``DailyHours`` has a ``DailyHours/Period``, which is
one of

- a start and end time, which OpenAIP writes as 00:00 to 00:00 when a facility is open all
  day (H24),
- a start time until sunset,
- sunrise until an end time,
- sunrise to sunset,
- by NOTAM, or
- unspecified, when no times are given and the day's remarks are all there is.

Times are in UTC.

Many records give their hours only as free text. Their ``OperatingHours/schedule`` is `nil`
and the hours are in ``OperatingHours/remarks``; a `nil` schedule does not mean the facility is
closed.

### Errors

A file or response that can't be read at all throws an ``OpenAIPError``. That covers a missing
file, a body that isn't JSON or isn't a list of records, a network or HTTP failure, and an error
response from the Core API.

A problem with one record is an ``OpenAIPRecordError``, passed to the error callback you give
to each reading method. Reading continues after one:

- ``OpenAIPRecordError/missingValue(layer:id:field:)`` — a value the record needs, such as its
  name or location, is absent. The record is skipped. A missing value inside a nested part, such as
  a runway's designator, skips only that part.
- ``OpenAIPRecordError/invalidValue(layer:id:field:value:)`` — a value is not a code in its code
  list, or is malformed, such as a bad frequency or an identifier with the wrong characters. The
  record is kept without the value.
- ``OpenAIPRecordError/undecodable(layer:index:reason:)`` — an element of the list isn't a record
  at all. The other elements are kept.

The callback receives each error in turn, so you can log it or collect it. The synchronous
reading methods call it as they read. ``ExportDownloader`` and ``CoreAPIClient`` read off the
caller's actor and call it in the caller's isolation once each file or response has been read,
so a callback that updates the caller's state needs no synchronization.
Passing no callback ignores them.

### Domain-Restricted Data

Coded values are enums whose raw values are OpenAIP's integer codes, such as ``AirportType``
and ``AirspaceType``, so `AirspaceType(rawValue: 4)` is a control zone. An unknown code is
never mapped to a default: it is reported as an invalid value. When OpenAIP adds a code,
SwiftOpenAIP reports it until the enum is extended, rather than silently reading it as
something it is not.

Where OpenAIP stores a string with structure, SwiftOpenAIP parses it: a pavement classification
number such as `40/F/A/W/T` becomes a ``Runway/PCN``, a DME channel such as `85X` becomes a
``DMEChannel``, a transponder code is checked to be four octal digits, and a country is checked to
be an ISO 3166-1 region (with `XK` for Kosovo, which ISO has not assigned).
