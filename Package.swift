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
        .library(name: "Memory Foreign Test Support", targets: ["Memory Foreign Test Support"]),
        .library(name: "Memory Map Test Support", targets: ["Memory Map Test Support"]),
        .library(name: "Memory Shared Test Support", targets: ["Memory Shared Test Support"]),
        .library(name: "Memory Lock Test Support", targets: ["Memory Lock Test Support"]),
        .library(name: "Memory", targets: ["Memory"]),

        .library(name: "Memory Foundation Integration", targets: ["Memory Foundation Integration"]),
        .library(name: "Memory Test Support", targets: ["Memory Test Support"]),
        .library(name: "Memory Aligned Test Support", targets: ["Memory Aligned Test Support"]),
        .library(name: "Memory Aligned", targets: ["Memory Aligned"]),
        .library(name: "Memory Small", targets: ["Memory Small"]),
        .library(name: "Memory Inline", targets: ["Memory Inline"]),
        .library(name: "Memory Allocator Arena", targets: ["Memory Allocator Arena"]),
        .library(
            name: "Memory Allocator",
            targets: ["Memory Allocator"]
        ),
        .library(
            name: "Memory Allocator Protocol",
            targets: ["Memory Allocator Protocol"]
        ),
        .library(
            name: "Memory Allocation",
            targets: ["Memory Allocation"]
        ),
        .library(
            name: "Memory Allocator Pool",
            targets: ["Memory Allocator Pool"]
        ),
        .library(
            name: "Memory Pool",
            targets: ["Memory Pool"]
        ),
        .library(
            name: "Memory Pool Test Support",
            targets: ["Memory Pool Test Support"]
        ),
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
        .trait(name: "MemoryAligned", description: "MemoryAligned integration"),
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
        .package(url: "https://github.com/rule-codes/index", branch: "main" ),
        .package(url: "https://github.com/rule-codes/ratio", branch: "main", traits: ["Difference"] ),
        .package(url: "https://github.com/rule-codes/difference", branch: "main"),
    ],
    targets: [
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
        .target(
            name: "Memory Foreign Test Support",
            dependencies: [
                .product(name: "Span Test Support", package: "span"),
                .target(name: "Memory Test Support", condition: .when(traits: ["Foreign"])),
                .target(name: "Memory", condition: .when(traits: ["Foreign"])),
            ],
            path: "Tests/Memory Foreign Test Support"
        ),
        .testTarget(
            name: "Absorbed swift-memory-map Tests",
            dependencies: [
                .target(name: "Memory", condition: .when(traits: ["Map"]))
            ],
            path: "Tests/Absorbed swift-memory-map Tests"
        ),
        .target(
            name: "Memory Map Test Support",
            dependencies: [
                .target(name: "Memory Test Support", condition: .when(traits: ["Map"])),
                .target(name: "Memory", condition: .when(traits: ["Map"])),
            ],
            path: "Tests/Memory Map Test Support"
        ),
        .testTarget(
            name: "Absorbed swift-memory-shared Tests",
            dependencies: [
                .target(name: "Memory", condition: .when(traits: ["Shared"]))
            ],
            path: "Tests/Absorbed swift-memory-shared Tests"
        ),
        .target(
            name: "Memory Shared Test Support",
            dependencies: [
                .target(name: "Memory Test Support", condition: .when(traits: ["Shared"])),
                .target(name: "Memory", condition: .when(traits: ["Shared"])),
            ],
            path: "Tests/Memory Shared Test Support"
        ),
        .testTarget(
            name: "Absorbed swift-memory-lock Tests",
            dependencies: [
                .target(name: "Memory", condition: .when(traits: ["Lock", "Map"]))
            ],
            path: "Tests/Absorbed swift-memory-lock Tests"
        ),
        .target(
            name: "Memory Lock Test Support",
            dependencies: [
                .target(name: "Memory", condition: .when(traits: ["Lock", "Map"]))
            ],
            path: "Tests/Memory Lock Test Support"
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
            ],
            path: "Sources/Memory"
        ),

        .target(
            name: "Memory Foundation Integration",
            dependencies: [
                .target(name: "Memory")
            ],
            path: "Sources/Memory Foundation Integration"
        ),
        .target(
            name: "Memory Test Support",
            dependencies: [
                .target(name: "Memory")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Memory Tests",
            dependencies: [
                .target(name: "Memory"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Ordinal", package: "ordinal"),
                .target(name: "Memory Test Support"),
            ],
            path: "Tests/Memory Tests"
        ),
        .testTarget(
            name: "Absorbed swift-memory-aligned Tests",
            dependencies: [
                .product(name: "Growth", package: "growth"),
                .product(name: "Index", package: "index"),
                .target(name: "Memory Aligned Test Support", condition: .when(traits: ["MemoryAligned"])),
            ],
            path: "Tests/Absorbed swift-memory-aligned Tests"
        ),
        .target(
            name: "Memory Aligned Test Support",
            dependencies: [
                .target(name: "Memory Test Support"),
                .target(name: "Memory Aligned", condition: .when(traits: ["MemoryAligned"])),
            ],
            path: "Tests/Memory Aligned Test Support"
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
        .target(
            name: "Memory Small",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .target(name: "Memory"),
                .product(name: "Tagged", package: "tagged"),
                .target(name: "Memory Allocator Protocol", condition: .when(traits: ["MemorySmall"])),
                .target(name: "Memory Inline", condition: .when(traits: ["MemorySmall"])),
            ],
            path: "Sources/Memory Small"
        ),
        .testTarget(
            name: "Absorbed swift-memory-inline Tests",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .target(name: "Memory Allocator Pool", condition: .when(traits: ["MemoryInline", "MemorySmall"])),
                .target(name: "Memory"),
                .product(name: "Tagged", package: "tagged"),
                .target(name: "Memory Allocator Arena", condition: .when(traits: ["MemoryInline", "MemorySmall"])),
                .target(name: "Memory Inline", condition: .when(traits: ["MemoryInline", "MemorySmall"])),
            ],
            path: "Tests/Absorbed swift-memory-inline Tests"
        ),
        .target(
            name: "Memory Inline",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .target(name: "Memory"),
                .target(name: "Memory Allocator Protocol", condition: .when(traits: ["MemoryInline", "MemorySmall"])),
            ],
            path: "Sources/Memory Inline"
        ),
        .testTarget(
            name: "Absorbed swift-memory-allocator-arena Tests",
            dependencies: [
                .target(name: "Memory"),
                .target(name: "Memory Allocator Arena", condition: .when(traits: ["MemoryAllocatorArena", "MemoryInline", "MemorySmall"])),
            ],
            path: "Tests/Absorbed swift-memory-allocator-arena Tests"
        ),
        .target(
            name: "Memory Allocator Arena",
            dependencies: [
                .target(name: "Memory"),
                .target(name: "Memory Allocator Protocol", condition: .when(traits: ["MemoryAllocatorArena", "MemoryInline", "MemorySmall"])),
                .target(name: "Memory Allocator", condition: .when(traits: ["MemoryAllocatorArena", "MemoryInline", "MemorySmall"])),
            ],
            path: "Sources/Memory Allocator Arena"
        ),
        .target(
            name: "Memory Allocator",
            dependencies: [
                .target(name: "Memory")
            ]
        ),
        .target(
            name: "Memory Allocator Protocol",
            dependencies: [
                .target(name: "Memory Allocator"),
                .product(name: "Cardinal", package: "cardinal"),
                .target(name: "Memory"),
                .product(name: "Tagged", package: "tagged"),
            ]
        ),
        .target(
            name: "Memory Allocator Pool",
            dependencies: [
                .product(name: "Carrier", package: "carrier"),

                .target(name: "Memory Allocator"),
                .target(name: "Memory Allocator Protocol"),
                .target(name: "Memory Pool"),
                .target(name: "Memory"),
                .product(name: "Index", package: "index"),
                .product(name: "Ratio", package: "ratio"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Bit", package: "bit"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Property", package: "property"),
            ]
        ),
        .target(
            name: "Memory Allocation",
            dependencies: [
                .target(name: "Memory"),
                .product(name: "Tagged", package: "tagged"),
            ]
        ),
        .target(
            name: "Memory Pool",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .target(name: "Memory"),
                .product(name: "Index", package: "index"),
                .product(name: "Tagged", package: "tagged"),
            ]
        ),
        .target(
            name: "Memory Pool Test Support",
            dependencies: [
                .target(name: "Memory Pool"),
                .product(name: "Cardinal", package: "cardinal"),
                .target(name: "Memory"),
                .product(name: "Index", package: "index"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Tests/Memory Pool Test Support"
        ),
        .testTarget(
            name: "Memory Allocator Pool Tests",
            dependencies: [
                .target(name: "Memory Allocator Pool"),
                .target(name: "Memory Allocator Protocol"),
                .target(name: "Memory Pool"),
                .target(name: "Memory"),
                .product(name: "Tagged", package: "tagged"),
            ]
        ),
        .testTarget(
            name: "Memory Allocation Tests",
            dependencies: [
                .target(name: "Memory Allocator"),
                .target(name: "Memory Allocator Protocol"),
                .product(name: "Cardinal", package: "cardinal"),
                .target(name: "Memory"),
                .product(name: "Tagged", package: "tagged"),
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
            .enableExperimentalFeature("RawLayout"),
            .treatAllWarnings(as: .error),
        ]
}
