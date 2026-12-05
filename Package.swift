// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "cursor",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Cursor", targets: ["Cursor"])
    ],
    traits: [
        .trait(
            name: "Collection",
            description: "Approved Collection integration",
            enabledTraits: []
        )
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/diagnostic", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/iterator",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/checkpoint",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/cardinal",
            branch: "main"
        ),
    ],
    targets: [
        .target(
            name: "Cursor",
            dependencies: [
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Checkpoint", package: "checkpoint"),
                .product(name: "Cardinal", package: "cardinal"),
            ],
            path: "Sources/Cursor"
        ),
        .testTarget(
            name: "Cursor Tests",
            dependencies: [
                .target(name: "Cursor"),
                .product(name: "Checkpoint Test Support", package: "checkpoint"),
                .product(name: "Diagnostic Test Support", package: "diagnostic"),
            ],
            path: "Tests/Cursor Tests",
            resources: [.copy("Fixtures")]
        ),
        .testTarget(
            name: "Approved Collection Cursor Tests",
            dependencies: [
                .target(name: "Cursor"),
                .product(name: "Cardinal", package: "cardinal"),
            ],
            path: "Tests/Approved Collection Cursor"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
