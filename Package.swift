// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "Clayzo",
  platforms: [.iOS(.v16), .macOS(.v13)],
  products: [.library(name: "Clayzo", targets: ["Clayzo"])],
  targets: [
    .binaryTarget(name: "Clayzo", url: "https://raw.githubusercontent.com/Clayzo/clayzo-swift/v0.3.26/Clayzo.xcframework.zip", checksum: "79392185074f25b4eaeddfd7b7e76ec48810633036f13d7a1fa6c7067c2d3838"),
  ]
)
