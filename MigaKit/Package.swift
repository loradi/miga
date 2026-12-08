// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MigaKit",
    platforms: [.iOS(.v17), .watchOS(.v10), .macOS(.v14)],
    products: [
        .library(name: "MigaKit", targets: ["MigaKit"])
    ],
    targets: [
        .target(name: "MigaKit"),
        .testTarget(name: "MigaKitTests", dependencies: ["MigaKit"])
    ]
)
