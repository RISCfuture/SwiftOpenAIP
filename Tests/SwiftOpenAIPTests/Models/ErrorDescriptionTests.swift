import Foundation
import SwiftOpenAIP
import Testing

@Suite
struct `Error descriptions` {
  @Test
  func `gives the index of an undecodable record without digit grouping`() throws {
    let error = OpenAIPRecordError.undecodable(layer: .obstacles, index: 12_345, reason: "bad type")
    let reason = try #require(error.failureReason)
    #expect(reason.contains("12345"))
    #expect(reason.contains("bad type"))
  }

  @Test(arguments: [
    OpenAIPRecordError.missingValue(layer: .airports, id: "apt-1", field: "runways.designator"),
    .invalidValue(layer: .airports, id: "apt-1", field: "runways.designator", value: "XYZ")
  ])
  func `identifies the record and the field at fault`(_ error: OpenAIPRecordError) throws {
    let reason = try #require(error.failureReason)
    #expect(reason.contains("apt-1"))
    #expect(reason.contains("runways.designator"))
    #expect(error.errorDescription != nil)
  }

  @Test
  func `distinguishes data that can't be read from data that can't be downloaded`() throws {
    let url = try #require(URL(string: "https://api.core.openaip.net/api/airports"))
    let readError = OpenAIPError.malformedJSON(reason: "unexpected end")
    let downloadError = OpenAIPError.HTTPError(status: 503, url: url)
    #expect(readError.errorDescription != downloadError.errorDescription)
    #expect(try #require(downloadError.failureReason).contains("503"))
    #expect(try #require(downloadError.failureReason).contains(url.absoluteString))
  }
}
