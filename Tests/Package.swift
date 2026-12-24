// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "testing",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    dependencies: [
        .package(path: "..")
    ],
    targets: [
        // Without MemberImportVisibility: here the members of every loaded module are in sight.
        .testTarget(
            name: "Cursor Integration Tests",
            dependencies: [
                .product(name: "Cursor", package: "cursor")
            ],
            path: "Cursor Integration Tests"
        )
    ],
    swiftLanguageModes: [.v6]
)
