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

        .library(
            name: "List Linked",
            targets: ["List Linked"]
        ),
        .library(
            name: "List Linked Primitive",
            targets: ["List Linked Primitive"]
        ),
    ],
    traits: [
        .trait(name: "BufferLinked", description: "List Linked: linked lists, over Buffer Linked")
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/index",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/buffer",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/buffer-linked",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/property",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/iterator",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/sequence",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/storage", branch: "main", traits: ["Generational", "Memory"]),
        .package(url: "https://github.com/rule-codes/memory", branch: "main", traits: ["Lock", "Map", "Shared", "Cursor"]),
    ],
    targets: [
        .testTarget(
            name: "Absorbed swift-list-index Tests",
            dependencies: [
                .target(name: "List"),
                .product(name: "Index", package: "index"),
            ],
            path: "Tests/Absorbed swift-list-index"
        ),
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
            name: "List Linked Primitive",
            dependencies: [
                .target(name: "List"),
                .product(name: "Index", package: "index"),
                .product(
                    name: "Buffer Linked Primitive",
                    package: "buffer-linked",
                    condition: .when(traits: ["BufferLinked"])
                ),
                .product(
                    name: "Buffer Linked",
                    package: "buffer-linked",
                    condition: .when(traits: ["BufferLinked"])
                ),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
            ],
            path: "Sources/List Linked Primitive"
        ),
        .target(
            name: "List Linked",
            dependencies: [
                .target(name: "List Linked Primitive"),
                .target(name: "List"),
                .product(name: "Index", package: "index"),
                .product(
                    name: "Buffer Linked Primitive",
                    package: "buffer-linked",
                    condition: .when(traits: ["BufferLinked"])
                ),
                .product(
                    name: "Buffer Linked",
                    package: "buffer-linked",
                    condition: .when(traits: ["BufferLinked"])
                ),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Property", package: "property"),
            ],
            path: "Sources/List Linked"
        ),
        .testTarget(
            name: "List Linked Tests",
            dependencies: [
                .target(name: "List Linked"),
                .product(name: "Buffer Test Support", package: "buffer", condition: .when(traits: ["BufferLinked"])),
                .product(name: "Index Test Support", package: "index"),
                .product(name: "Iterator", package: "iterator"),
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
