# SwiftOpenAIP

- Use `Location` for positions, with its `elevation` where the data gives one, rather than
  separate latitude, longitude, and elevation properties.
- Make model properties read-only (`let`). If they must be read-write for initialization
  purposes, use `private(set)`.
- Represent coded values as enums with `Int` raw values equal to the OpenAIP code, so
  `init?(rawValue:)` is the code parser. Anything outside the code list is reported through the
  builder's `code(...)` helper as an `OpenAIPRecordError.invalidValue`, never mapped to a
  default or an `other` case.
- When building enums or other custom types, you MUST use live data downloaded by
  SwiftOpenAIP_E2E to discover all possible values (`swift run -c release SwiftOpenAIP_E2E`,
  then look in `.SwiftOpenAIP_TestData/<date>/`), across all countries. Do NOT rely on the test
  fixtures in `Tests/SwiftOpenAIPTests/Fixtures` - they are trimmed and incomplete. Use the JSON
  Schemas at `https://api.core.openaip.net/api/schemas/response/<type>/<type>-schema.json` to
  interpret the values you find.
- Report a problem with a single record through the error callback and keep reading; throw
  `OpenAIPError` only when the data can't be read at all.
- A model property is read from both exports and the Core API, which share the record shape.
- The package builds and tests on Linux with FoundationNetworking and FoundationXML.
  `ExportDownloader` downloads through AsyncHTTPClient there (a Linux-only dependency): the
  export host sends `Content-Encoding: utf-8`, which FoundationNetworking's libcurl rejects.
  Network tests stub `URLSession`, so check downloads on Linux with the E2E tool in a
  `swift:6.4` container.
  `String(localized:)` there is the shim in `LinuxLocalization.swift`, which does not support
  `format:` interpolation.
- Edge cases are tested with small records built in the tests; realistic paths use the trimmed
  real fixtures in `Tests/SwiftOpenAIPTests/Fixtures`. Keep OpenAIP's CC BY-NC 4.0 attribution
  in the README when adding fixtures.
- Never print or store an OpenAIP API key. `SwiftOpenAIP_E2E --api` reads it from the
  `OPENAIP_API_KEY` environment variable.
