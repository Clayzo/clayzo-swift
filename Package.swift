// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "Clayzo",
  platforms: [.iOS(.v16), .macOS(.v13)],
  products: [.library(name: "Clayzo", targets: ["Clayzo"])],
  targets: [
    .binaryTarget(name: "Clayzo", url: "https://raw.githubusercontent.com/Clayzo/clayzo-swift/v0.3.30/Clayzo.xcframework.zip", checksum: "9d18c0f56d24101cf745b4484c9737bfb521118af2cb723cea28222ea6b33e2d"),
  ]
)
