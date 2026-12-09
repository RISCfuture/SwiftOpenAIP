# ``SwiftOpenAIP/CoreAPIClient``

## Topics

### Creating a Client

- ``init(apiKey:session:baseURL:)``
- ``defaultBaseURL``

### Fetching Records

- ``record(_:id:errorCallback:)``
- ``page(_:filter:page:limit:errorCallback:)``
- ``records(_:filter:errorCallback:)``
- ``RCAirfieldAirspaces(filter:errorCallback:)``
- ``specialRulesAreaAirspaces(filter:errorCallback:)``

### Fetching Images

- ``image(filename:)``
