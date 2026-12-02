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

        .library(name: "List Foundation Integration", targets: ["List Foundation Integration"]),
        .library(name: "List Test Support", targets: ["List Test Support"]),
        .library(
            name: "List Linked",
            targets: ["List Linked"]
        ),
        .library(
            name: "List Linked Primitive",
            targets: ["List Linked Primitive"]
        ),
        .library(
            name: "List Linked Test Support",
            targets: ["List Linked Test Support"]
        ),
    ],
    traits: [
        .trait(name: "BufferLinked", description: "List Linked: linked lists, over Buffer Linked"),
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

        .target(
            name: "List Foundation Integration",
            dependencies: [
                .target(name: "List")
            ],
            path: "Sources/List Foundation Integration"
        ),
        .target(
            name: "List Test Support",
            dependencies: [
                .target(name: "List"),
                .product(name: "Index Test Support", package: "index"),
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "List Tests",
            dependencies: [
                .target(name: "List"),
                .target(name: "List Test Support"),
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
                    package: "buffer-linked", condition: .when(traits: ["BufferLinked"])),
                .product(
                    name: "Buffer Linked",
                    package: "buffer-linked", condition: .when(traits: ["BufferLinked"])),
                .product(name: "Iterator", package: "iterator", condition: .when(traits: ["BufferLinked"])),
                .product(name: "Storage", package: "storage", condition: .when(traits: ["BufferLinked"])),
                .product(name: "Memory", package: "memory", condition: .when(traits: ["BufferLinked"])),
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
                    package: "buffer-linked", condition: .when(traits: ["BufferLinked"])),
                .product(
                    name: "Buffer Linked",
                    package: "buffer-linked", condition: .when(traits: ["BufferLinked"])),
                .product(name: "Iterator", package: "iterator", condition: .when(traits: ["BufferLinked"])),
                .product(name: "Sequence", package: "sequence", condition: .when(traits: ["BufferLinked"])),
                .product(name: "Property", package: "property"),
            ],
            path: "Sources/List Linked"
        ),
        .target(
            name: "List Linked Test Support",
            dependencies: [
                .target(name: "List Linked"),
                .product(
                    name: "Buffer Test Support",
                    package: "buffer", condition: .when(traits: ["BufferLinked"])),
                .product(name: "Index Test Support", package: "index"),
            ],
            path: "Tests/List Linked Test Support"
        ),
        .testTarget(
            name: "List Linked Tests",
            dependencies: [
                .target(name: "List Linked"),
                .target(name: "List Linked Test Support"),
                .product(name: "Iterator", package: "iterator", condition: .when(traits: ["BufferLinked"])),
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
