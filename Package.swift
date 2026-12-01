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
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/index",
            branch: "main"
        )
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
