// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "Clayzo",
  platforms: [.iOS(.v16), .macOS(.v13)],
  products: [.library(name: "Clayzo", targets: ["Clayzo"])],
  targets: [
    .binaryTarget(name: "Clayzo", url: "https://raw.githubusercontent.com/Clayzo/clayzo-swift/v0.3.25/Clayzo.xcframework.zip", checksum: "d1224c4b5af98a34ae145fc408e1d4822bf06363e3f9d1d0b5f1e39ba6185287"),
  ]
)
