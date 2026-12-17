// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "AmadiohaDeviceIntelligence",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
    ],
    products: [
        .library(
            name: "AmadiohaDeviceIntelligence",
            targets: ["AmadiohaDeviceIntelligence"]
        ),
    ],
    targets: [
        .target(
            name: "AmadiohaDeviceIntelligence",
            path: "Sources/AmadiohaDeviceIntelligence"
        ),
        .testTarget(
            name: "AmadiohaDeviceIntelligenceTests",
            dependencies: ["AmadiohaDeviceIntelligence"],
            path: "Tests/AmadiohaDeviceIntelligenceTests"
        ),
    ]
)
