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
        .library(name: "Memory Peak Test Support", targets: ["Memory Peak Test Support"]),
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
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Memory",
            dependencies: [
                .product(name: "Cursor", package: "cursor"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Map"])),
                .product(name: "Carrier", package: "carrier"),
                .product(name: "Error", package: "error"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Property", package: "property"),
                .product(name: "Sequence", package: "sequence", condition: .when(traits: ["Sequence"])),
                .product(name: "Span", package: "span"),
                .product(name: "Bit", package: "bit"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Ratio", package: "ratio"),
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
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Growth"])),
                .product(name: "Growth", package: "growth", condition: .when(traits: ["Growth"])),
                .product(name: "Index", package: "index", condition: .when(traits: ["Growth"])),
                .target(name: "Memory"),
                .product(name: "Ordinal", package: "ordinal", condition: .when(traits: ["Growth"])),
                .product(name: "Span", package: "span", condition: .when(traits: ["Growth"])),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Growth"])),
            ],
            path: "Sources/Memory Aligned"
        ),
        .target(
            name: "Memory Peak Test Support",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .target(name: "Memory"),
            ],
            path: "Tests/Memory Peak Test Support",
            swiftSettings: [.enableExperimentalFeature("Extern")]
        ),
        .target(
            name: "Memory Small",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["MemorySmall"])),
                .target(name: "Memory"),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["MemorySmall"])),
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
                .product(name: "Carrier", package: "carrier"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Property", package: "property"),
                .product(name: "Ratio", package: "ratio"),
                .product(name: "Span", package: "span"),
                .target(name: "Memory Test Support"),
                .target(name: "Memory Foreign Test Support", condition: .when(traits: ["Foreign"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Map"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ],
            path: "Tests/Memory Tests"
        ),
        .testTarget(
            name: "Memory Allocation Tests",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .target(name: "Memory"),
                .target(name: "Memory Allocation"),
            ]
        ),
        .testTarget(
            name: "Memory Aligned Tests",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Growth", package: "growth", condition: .when(traits: ["Growth"])),
                .product(name: "Index", package: "index"),
                .target(name: "Memory"),
                .target(name: "Memory Aligned"),
            ]
        ),
        .testTarget(
            name: "Memory Small Tests",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .target(name: "Memory"),
                .product(name: "Tagged", package: "tagged"),
                .target(name: "Memory Inline", condition: .when(traits: ["MemorySmall"])),
                .target(name: "Memory Small"),
            ]
        ),
        .testTarget(
            name: "Memory Inline Tests",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .target(name: "Memory"),
                .product(name: "Tagged", package: "tagged"),
                .target(name: "Memory Allocator Arena", condition: .when(traits: ["MemoryInline"])),
                .target(name: "Memory Inline"),
            ]
        ),
        .testTarget(
            name: "Memory Allocator Arena Tests",
            dependencies: [
                .target(name: "Memory"),
                .target(name: "Memory Allocator Arena"),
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
