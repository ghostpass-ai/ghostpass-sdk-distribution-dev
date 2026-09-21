// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "GoPassSDK-Dev",
  platforms: [.iOS(.v15)],
  products: [
      .library(name: "GoPassSDK", targets: ["GoPassSDK"])
  ],
  targets: [
      .binaryTarget(
          name: "GoPassSDK",
          url: "https://github.com/ghostpass-ai/ghostpass-sdk-distribution-dev/releases/download/1.1.3/GoPassSDK.xcframework.zip",
          checksum: "ca029cb6668880d958c0ec24c0fde7ab715e3c9aa5539c158bd05df8867ab12b"
      )
  ]
)
