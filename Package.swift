// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "Clayzo",
  platforms: [.iOS(.v16), .macOS(.v13)],
  products: [.library(name: "Clayzo", targets: ["Clayzo"])],
  targets: [
    .binaryTarget(name: "Clayzo", url: "https://raw.githubusercontent.com/Clayzo/clayzo-swift/v0.3.27/Clayzo.xcframework.zip", checksum: "7f8529ff79bdb1df30f70ff8e2ee7794d46142a435f3e81c3147617b49d13c0e"),
  ]
)
