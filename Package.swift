// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-2822",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "RFC 2822", targets: ["RFC 2822"]),
        .library(name: "RFC 2822 Foundation", targets: ["RFC 2822 Foundation"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/binary",
            branch: "main",
            traits: ["Serializer"]
        ),
        .package(url: "https://github.com/rule-codes/incits-4-1986", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/parser",
            branch: "main",
            traits: ["Append", "IteratorLeaves", "Map", "Product", "Skip", "Either", "Iterator", "Collection"]
        ),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main", traits: ["Parser", "Serializer"]),
    ],
    targets: [
        .target(
            name: "RFC 2822",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "Binary", package: "binary"),
                .product(name: "INCITS 4 1986", package: "incits-4-1986"),
                .product(name: "Parser", package: "parser"),
                .product(name: "ASCII", package: "ascii"),
            ]
        ),
        .target(
            name: "RFC 2822 Foundation",
            dependencies: [
                .target(name: "RFC 2822")
            ]
        ),
        .testTarget(
            name: "RFC 2822 Foundation Tests",
            dependencies: [
                .target(name: "RFC 2822")
            ]
        ),
        .testTarget(
            name: "RFC 2822 Tests",
            dependencies: [
                .target(name: "RFC 2822")
            ]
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
