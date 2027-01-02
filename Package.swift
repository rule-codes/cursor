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
        .library(name: "Cursor", targets: ["Cursor"]),
        .library(name: "Cursor Test Support", targets: ["Cursor Test Support"]),
    ],
    traits: [
        .trait(
            name: "Collection",
            description: "Approved Collection integration",
            enabledTraits: []
        )
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/compiler", branch: "main"),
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
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Collection"])),
            ],
            path: "Sources/Cursor"
        ),
        .target(
            name: "Cursor Test Support",
            dependencies: [
                .target(name: "Cursor")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Cursor Tests",
            dependencies: [
                .target(name: "Cursor"),
                .target(name: "Cursor Test Support"),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Collection"])),
                .product(name: "Checkpoint Test Support", package: "checkpoint"),
                .product(name: "Compiler Test Support", package: "compiler"),
            ],
            path: "Tests/Cursor Tests",
            resources: [.copy("Fixtures")]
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
