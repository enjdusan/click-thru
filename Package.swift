// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ClickThru",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(name: "ClickThru"),
        .testTarget(name: "ClickThruTests", dependencies: ["ClickThru"]),
    ]
)
