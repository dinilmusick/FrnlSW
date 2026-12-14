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
    dependencies: [
        .package(url: "https://github.com/dinilmusick/GutSW.git", branch: "main"),
        .package(url: "https://github.com/dinilmusick/KrnlSW.git", branch: "main")
    ],
    targets: [
        .target(
            name: "FrnlSW",
            dependencies: [
                .product(name: "GutSW", package: "GutSW"),
                .product(name: "KrnlSW", package: "KrnlSW")
            ]
        ),
        .testTarget(
            name: "FrnlSWTests",
            dependencies: [
                "FrnlSW",
                .product(name: "GutSW", package: "GutSW"),
                .product(name: "KrnlSW", package: "KrnlSW")
            ]
        )
    ]
)
