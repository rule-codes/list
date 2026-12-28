// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "list",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "List", targets: ["List"]),
        .library(name: "List Linked", targets: ["List Linked"]),
    ],
    traits: [
        .trait(name: "BufferLinked", description: "List Linked: linked lists, over Buffer Linked")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/random", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/index",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/buffer", branch: "main", traits: ["Linked"]),
    ],
    targets: [
        .target(
            name: "List",
            dependencies: [
                .product(name: "Index", package: "index")
            ],
            path: "Sources/List"
        ),

        .testTarget(
            name: "List Tests",
            dependencies: [
                .target(name: "List")
            ],
            path: "Tests/List Tests"
        ),
        .target(
            name: "List Linked",
            dependencies: [
                .target(name: "List"),
                .product(name: "Index", package: "index", condition: .when(traits: ["BufferLinked"])),
                .product(name: "Buffer Linked", package: "buffer", condition: .when(traits: ["BufferLinked"])),
            ],
            path: "Sources/List Linked"
        ),
        .testTarget(
            name: "List Linked Tests",
            dependencies: [
                .target(name: "List Linked"),
                .product(name: "Buffer Test Support", package: "buffer", condition: .when(traits: ["BufferLinked"])),
                .product(name: "Index Test Support", package: "index", condition: .when(traits: ["BufferLinked"])),
                .product(name: "Random", package: "random", condition: .when(traits: ["BufferLinked"])),
            ],
            path: "Tests/List Linked Tests"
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
