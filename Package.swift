// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "NotEepy",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "NotEepyCore"),
        .executableTarget(name: "NotEepy", dependencies: ["NotEepyCore"]),
        .testTarget(name: "NotEepyCoreTests", dependencies: ["NotEepyCore"]),
    ]
)
