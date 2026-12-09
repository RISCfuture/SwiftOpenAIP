// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let swiftSettings: [SwiftSetting] = [
  .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
  .enableUpcomingFeature("InferIsolatedConformances"),
  .enableUpcomingFeature("ImmutableWeakCaptures"),
  .enableUpcomingFeature("MemberImportVisibility"),
  .enableUpcomingFeature("ExistentialAny"),
  .enableUpcomingFeature("InternalImportsByDefault"),
  .strictMemorySafety()
]

let package = Package(
  name: "SwiftOpenAIP",
  defaultLocalization: "en",
  platforms: [.macOS(.v27), .iOS(.v27), .watchOS(.v27), .tvOS(.v27), .visionOS(.v27)],
  products: [
    .library(
      name: "SwiftOpenAIP",
      targets: ["SwiftOpenAIP"]
    )
  ],
  dependencies: [
    .package(url: "https://github.com/apple/swift-argument-parser", from: "1.8.2"),
    .package(url: "https://github.com/apple/swift-nio.git", from: "2.106.0"),
    .package(url: "https://github.com/swift-server/async-http-client.git", from: "1.37.1"),
    .package(url: "https://github.com/swiftlang/swift-docc-plugin.git", from: "1.5.0")
  ],
  targets: [
    .target(
      name: "SwiftOpenAIP",
      dependencies: [
        .product(
          name: "AsyncHTTPClient",
          package: "async-http-client",
          condition: .when(platforms: [.linux])
        ),
        .product(name: "NIOCore", package: "swift-nio", condition: .when(platforms: [.linux])),
        .product(name: "NIOHTTP1", package: "swift-nio", condition: .when(platforms: [.linux]))
      ],
      resources: [.process("Resources")],
      swiftSettings: swiftSettings
    ),
    .testTarget(
      name: "SwiftOpenAIPTests",
      dependencies: ["SwiftOpenAIP"],
      resources: [.copy("Fixtures")],
      swiftSettings: swiftSettings
    ),
    .executableTarget(
      name: "SwiftOpenAIP_E2E",
      dependencies: [
        "SwiftOpenAIP",
        .product(name: "ArgumentParser", package: "swift-argument-parser")
      ],
      swiftSettings: swiftSettings
    )
  ],
  swiftLanguageModes: [.v5, .v6]
)
