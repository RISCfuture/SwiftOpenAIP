/// A photo or chart attached to a record. Its file is served by the Core API.
public struct Image: Sendable, Codable, Hashable {

  /// The image's filename on OpenAIP's file server.
  public let filename: String

  /// A description of the image.
  public let description: String?

  /**
   Creates an image reference.

   - Parameters:
     - filename: The image's filename on OpenAIP's file server.
     - description: A description of the image.
   */
  public init(filename: String, description: String? = nil) {
    self.filename = filename
    self.description = description
  }
}
