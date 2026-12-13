// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "FrnlSW",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "FrnlSW",
            targets: ["FrnlSW"]
        )
    ],
    targets: [
        .target(
            name: "FrnlSW"
        ),
        .testTarget(
            name: "FrnlSWTests",
            dependencies: ["FrnlSW"]
        )
    ]
)
