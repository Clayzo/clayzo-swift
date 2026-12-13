// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "Clayzo",
  platforms: [.iOS(.v16), .macOS(.v13)],
  products: [.library(name: "Clayzo", targets: ["Clayzo"])],
  targets: [
    .binaryTarget(name: "Clayzo", url: "https://raw.githubusercontent.com/Clayzo/clayzo-swift/v0.3.28/Clayzo.xcframework.zip", checksum: "23b0972f332dc0a5c7f12db99f0c2639af1df4f63fd0766d47369cc07eeddbc6"),
  ]
)
