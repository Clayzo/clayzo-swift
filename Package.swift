// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "Clayzo",
  platforms: [.iOS(.v16), .macOS(.v13)],
  products: [.library(name: "Clayzo", targets: ["Clayzo"])],
  targets: [
    .binaryTarget(name: "Clayzo", url: "https://raw.githubusercontent.com/Clayzo/clayzo-swift/v0.3.29/Clayzo.xcframework.zip", checksum: "80c9372da7e3cfb1a30a9401f3eda6f1ad7899f5f4880469899c337231c81e4a"),
  ]
)
