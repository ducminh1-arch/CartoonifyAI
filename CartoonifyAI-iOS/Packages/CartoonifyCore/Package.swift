// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CartoonifyCore",
    platforms: [
        .iOS(.v15),
        .macOS(.v12)
    ],
    products: [
        .library(
            name: "CartoonifyCore",
            targets: ["CartoonifyCore"]
        )
    ],
    targets: [
        .target(
            name: "CartoonifyCore",
            dependencies: []
        ),
        .testTarget(
            name: "CartoonifyCoreTests",
            dependencies: ["CartoonifyCore"]
        )
    ]
)

