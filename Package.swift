// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "NotEepy",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/sparkle-project/Sparkle", from: "2.10.1"),
    ],
    targets: [
        .target(name: "NotEepyCore"),
        .executableTarget(
            name: "NotEepy",
            dependencies: ["NotEepyCore", .product(name: "Sparkle", package: "Sparkle")],
            // scripts/build-app.sh puts Sparkle.framework in Contents/Frameworks.
            linkerSettings: [.unsafeFlags(["-Xlinker", "-rpath", "-Xlinker", "@executable_path/../Frameworks"])]
        ),
        .testTarget(name: "NotEepyCoreTests", dependencies: ["NotEepyCore"]),
    ]
)
