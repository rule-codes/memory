// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "memory",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Memory", targets: ["Memory"]),
        .library(name: "Memory Allocation", targets: ["Memory Allocation"]),
        .library(name: "Memory Aligned", targets: ["Memory Aligned"]),
        .library(name: "Memory Small", targets: ["Memory Small"]),
        .library(name: "Memory Inline", targets: ["Memory Inline"]),
        .library(name: "Memory Allocator Arena", targets: ["Memory Allocator Arena"]),
        .library(name: "Memory Test Support", targets: ["Memory Test Support"]),
        .library(name: "Memory Foreign Test Support", targets: ["Memory Foreign Test Support"]),
    ],
    traits: [
        .trait(name: "Carrier", description: "Carrier integration"),
        .trait(name: "TaggedMemory", description: "TaggedMemory integration"),
        .trait(name: "Lock", description: "Lock integration"),
        .trait(name: "Shared", description: "Shared integration"),
        .trait(name: "Map", description: "Map integration", enabledTraits: ["Lock"]),
        .trait(name: "Foreign", description: "Foreign integration"),
        .trait(name: "Cursor", description: "Cursor integration"),
        .trait(name: "Sequence", description: "Sequence integration", enabledTraits: ["Cursor"]),
        .trait(name: "MemoryAllocatorArena", description: "MemoryAllocatorArena integration"),
        .trait(name: "MemoryInline", description: "MemoryInline integration", enabledTraits: ["MemoryAllocatorArena"]),
        .trait(name: "MemorySmall", description: "MemorySmall integration", enabledTraits: ["MemoryInline"]),
        .trait(name: "Growth", description: "Growth integration"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/cursor", branch: "main"),
        .package(url: "https://github.com/rule-codes/carrier", branch: "main"),
        .package(url: "https://github.com/rule-codes/sequence", branch: "main"),
        .package(url: "https://github.com/rule-codes/iterator", branch: "main"),
        .package(url: "https://github.com/rule-codes/span", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/error", branch: "main"),
        .package(url: "https://github.com/rule-codes/property", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/bit",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/cardinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ordinal",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/growth", branch: "main"),
        .package(url: "https://github.com/rule-codes/index", branch: "main"),
        .package(url: "https://github.com/rule-codes/ratio", branch: "main", traits: ["Difference"]),
        .package(url: "https://github.com/rule-codes/difference", branch: "main"),
    ],
    targets: [
        .target(
            name: "Memory",
            dependencies: [
                .product(name: "Cursor", package: "cursor"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Carrier", package: "carrier"),
                .product(name: "Error", package: "error"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Property", package: "property"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Span", package: "span"),
                .product(name: "Bit", package: "bit"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Ratio", package: "ratio"),
                .product(name: "Difference", package: "difference"),
            ],
            path: "Sources/Memory"
        ),
        .target(
            name: "Memory Allocation",
            dependencies: [
                .target(name: "Memory"),
                .product(name: "Tagged", package: "tagged"),
            ]
        ),
        .target(
            name: "Memory Aligned",
            dependencies: [
                .product(name: "Byte", package: "byte"),
                .product(name: "Growth", package: "growth"),
                .product(name: "Index", package: "index"),
                .target(name: "Memory"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Span", package: "span"),
            ],
            path: "Sources/Memory Aligned"
        ),
        .target(
            name: "Memory Small",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .target(name: "Memory"),
                .product(name: "Tagged", package: "tagged"),
                .target(name: "Memory Inline", condition: .when(traits: ["MemorySmall"])),
            ],
            path: "Sources/Memory Small"
        ),
        .target(
            name: "Memory Inline",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .target(name: "Memory"),
            ],
            path: "Sources/Memory Inline",
            swiftSettings: [.enableExperimentalFeature("RawLayout")]
        ),
        .target(
            name: "Memory Allocator Arena",
            dependencies: [
                .target(name: "Memory")
            ],
            path: "Sources/Memory Allocator Arena"
        ),
        .target(
            name: "Memory Test Support",
            dependencies: [
                .target(name: "Memory")
            ],
            path: "Tests/Support"
        ),
        .target(
            name: "Memory Foreign Test Support",
            dependencies: [
                .product(name: "Span", package: "span"),
                .target(name: "Memory Test Support", condition: .when(traits: ["Foreign"])),
                .target(name: "Memory", condition: .when(traits: ["Foreign"])),
            ],
            path: "Tests/Memory Foreign Test Support"
        ),
        .testTarget(
            name: "Memory Tests",
            dependencies: [
                .target(name: "Memory"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Ratio", package: "ratio"),
                .target(name: "Memory Test Support"),
            ],
            path: "Tests/Memory Tests"
        ),
        .testTarget(
            name: "Memory Allocation Tests",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .target(name: "Memory"),
                .product(name: "Tagged", package: "tagged"),
            ]
        ),
        .testTarget(
            name: "Absorbed Memory Sequence Tests",
            dependencies: [
                .product(name: "Span", package: "span"),
                .target(name: "Memory", condition: .when(traits: ["Sequence"])),
            ],
            path: "Tests/Absorbed Memory Sequence Tests"
        ),
        .testTarget(
            name: "Absorbed Owned Memory Cursor Tests",
            dependencies: [
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Span", package: "span"),
                .target(name: "Memory", condition: .when(traits: ["Cursor", "Sequence"])),
            ],
            path: "Tests/Absorbed Owned Memory Cursor Tests"
        ),
        .testTarget(
            name: "Absorbed swift-memory-foreign Tests",
            dependencies: [
                .target(name: "Memory Foreign Test Support", condition: .when(traits: ["Foreign"])),
                .target(name: "Memory", condition: .when(traits: ["Foreign"])),
            ],
            path: "Tests/Absorbed swift-memory-foreign Tests"
        ),
        .testTarget(
            name: "Absorbed swift-memory-map Tests",
            dependencies: [
                .target(name: "Memory", condition: .when(traits: ["Map"]))
            ],
            path: "Tests/Absorbed swift-memory-map Tests"
        ),
        .testTarget(
            name: "Absorbed swift-memory-shared Tests",
            dependencies: [
                .target(name: "Memory", condition: .when(traits: ["Shared"]))
            ],
            path: "Tests/Absorbed swift-memory-shared Tests"
        ),
        .testTarget(
            name: "Absorbed swift-memory-lock Tests",
            dependencies: [
                .target(name: "Memory", condition: .when(traits: ["Lock", "Map"]))
            ],
            path: "Tests/Absorbed swift-memory-lock Tests"
        ),
        .testTarget(
            name: "Absorbed swift-memory-tagged Tests",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Tagged", package: "tagged"),
                .target(name: "Memory", condition: .when(traits: ["TaggedMemory"])),
            ],
            path: "Tests/Absorbed swift-memory-tagged Tests"
        ),
        .testTarget(
            name: "Absorbed swift-memory-carrier Tests",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Carrier", package: "carrier"),
                .product(name: "Property", package: "property"),
                .target(name: "Memory", condition: .when(traits: ["Carrier"])),
            ],
            path: "Tests/Absorbed swift-memory-carrier Tests"
        ),
        .testTarget(
            name: "Absorbed swift-memory-aligned Tests",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Growth", package: "growth"),
                .product(name: "Index", package: "index"),
                .target(name: "Memory"),
                .target(name: "Memory Aligned", condition: .when(traits: ["Growth"])),
            ],
            path: "Tests/Absorbed swift-memory-aligned Tests"
        ),
        .testTarget(
            name: "Absorbed swift-memory-small Tests",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .target(name: "Memory"),
                .product(name: "Tagged", package: "tagged"),
                .target(name: "Memory Inline", condition: .when(traits: ["MemorySmall"])),
                .target(name: "Memory Small", condition: .when(traits: ["MemorySmall"])),
            ],
            path: "Tests/Absorbed swift-memory-small Tests"
        ),
        .testTarget(
            name: "Absorbed swift-memory-inline Tests",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .target(name: "Memory"),
                .product(name: "Tagged", package: "tagged"),
                .target(name: "Memory Allocator Arena", condition: .when(traits: ["MemoryInline", "MemorySmall"])),
                .target(name: "Memory Inline", condition: .when(traits: ["MemoryInline", "MemorySmall"])),
            ],
            path: "Tests/Absorbed swift-memory-inline Tests"
        ),
        .testTarget(
            name: "Absorbed swift-memory-allocator-arena Tests",
            dependencies: [
                .target(name: "Memory"),
                .target(name: "Memory Allocator Arena", condition: .when(traits: ["MemoryAllocatorArena", "MemoryInline", "MemorySmall"])),
            ],
            path: "Tests/Absorbed swift-memory-allocator-arena Tests"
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
