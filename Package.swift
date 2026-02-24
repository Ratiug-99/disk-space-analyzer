// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "DiskAnalyzer",
    platforms: [
        .macOS(.v14)
    ],
    targets: [
        .executableTarget(
            name: "DiskAnalyzer",
            path: "Sources/DiskAnalyzer"
        ),
        .testTarget(
            name: "DiskAnalyzerTests",
            dependencies: ["DiskAnalyzer"],
            path: "Tests/DiskAnalyzerTests"
        )
    ]
)
