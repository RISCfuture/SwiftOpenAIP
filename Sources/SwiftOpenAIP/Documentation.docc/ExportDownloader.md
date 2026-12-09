# ``SwiftOpenAIP/ExportDownloader``

## Topics

### Creating a Downloader

- ``init(baseURL:)``
- ``init(session:baseURL:)``
- ``defaultBaseURL``

### Listing Exports

- ``files()``
- ``data(of:)``

### Downloading Records

- ``records(_:country:errorCallback:)``
- ``RCAirfieldAirspaces(country:errorCallback:)``
- ``specialRulesAreaAirspaces(country:errorCallback:)``
- ``dataset(countries:layers:errorCallback:)``
