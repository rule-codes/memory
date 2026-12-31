# memory

Use this package when you work with raw bytes by address: checking or rounding to a power-of-two alignment, holding a pointer as a typed address, owning an allocation, or adopting memory that some other runtime will free.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/memory", branch: "main")`
- `.product(name: "Memory", package: "memory")`
- `.product(name: "Memory Allocation", package: "memory")`
- `.product(name: "Memory Aligned", package: "memory")`
- `.product(name: "Memory Small", package: "memory")`
- `.product(name: "Memory Inline", package: "memory")`
- `.product(name: "Memory Allocator Arena", package: "memory")`
- `.product(name: "Memory Test Support", package: "memory")`
- `.product(name: "Memory Peak Test Support", package: "memory")`
- `.product(name: "Memory Foreign Test Support", package: "memory")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Memory` (library)
- `Memory Allocation` (library)
- `Memory Aligned` (library)
- `Memory Small` (library)
- `Memory Inline` (library)
- `Memory Allocator Arena` (library)
- `Memory Test Support` (library)
- `Memory Peak Test Support` (library)
- `Memory Foreign Test Support` (library)

## Traits

- `Carrier`
- `TaggedMemory`
- `Lock`
- `Shared`
- `Map`
- `Foreign`
- `Cursor`
- `Sequence`
- `MemoryAllocatorArena`
- `MemoryInline`
- `MemorySmall`
- `Growth`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Memory

- `Memory` (enum)
- `Memory.Address` (typealias)
- `Memory.Alignable` (protocol)
- `Memory.Alignment` (struct)
- `Memory.Alignment.Align` (enum)
- `Memory.Alignment.Error` (enum)
- `Memory.Allocatable` (typealias)
- `Memory.Allocating` (typealias)
- `Memory.Allocator` (struct)
- `Memory.Allocator.Error` (enum)
- `Memory.Allocator.Pool` (struct)
- `Memory.Allocator.Pool.Error` (typealias)
- `Memory.Allocator.Pool.Slot` (typealias)
- `Memory.Allocator.Protocol` (typealias)
- `Memory.Capacity` (typealias)
- `Memory.Cursor` (struct)
- `Memory.Cursor.Element` (typealias)
- `Memory.Cursor.Failure` (typealias)
- `Memory.Foreign` (struct)
- `Memory.Growable` (protocol)
- `Memory.Heap` (struct)
- `Memory.Layout` (struct)
- `Memory.Layout.Error` (enum)
- `Memory.Lock` (enum)
- `Memory.Lock.All` (enum)
- `Memory.Lock.All.Options` (struct)
- `Memory.Lock.Error` (enum)
- `Memory.Lock.Kind` (enum)
- `Memory.Lock.Token` (struct)
- `Memory.Map` (struct)
- `Memory.Map.Access` (struct)
- `Memory.Map.Access.Allows` (struct)
- `Memory.Map.Advice` (struct)
- `Memory.Map.Anonymous` (enum)
- `Memory.Map.Element` (typealias)
- `Memory.Map.Error` (enum)
- `Memory.Map.Error.Validation` (enum)
- `Memory.Map.File` (enum)
- `Memory.Map.Options` (struct)
- `Memory.Map.Protection` (struct)
- `Memory.Map.Region` (struct)
- `Memory.Map.Safety` (enum)
- `Memory.Map.Safety.Default` (enum)
- `Memory.Map.Safety.Scope` (enum)
- `Memory.Map.Sharing` (enum)
- `Memory.Map.Sync` (enum)
- `Memory.Map.Sync.Options` (struct)
- `Memory.Page` (enum)
- `Memory.Page.Size` (typealias)
- `Memory.Physical` (enum)
- `Memory.Pool` (enum)
- `Memory.Pool.Count` (typealias)
- `Memory.Pool.Error` (enum)
- `Memory.Pool.Protocol` (protocol)
- `Memory.Pool.Slot` (enum)
- `Memory.Pooling` (typealias)
- `Memory.Region` (protocol)
- `Memory.Shared` (enum)
- `Memory.Shared.Access` (struct)
- `Memory.Shared.Error` (enum)
- `Memory.Shared.Options` (struct)
- `Memory.Shift` (struct)
- `Memory.Shift.Error` (enum)
- `Tagged.Error` (enum)

### Memory_Aligned

- `Memory.Aligned` (struct)
- `Memory.Aligned.Element` (typealias)
- `Memory.Aligned.Error` (enum)
- `Memory.Aligned.Scalar` (typealias)
- `Memory.Aligned.Space` (enum)

### Memory_Allocation

- `Memory.Allocation` (enum)
- `Memory.Allocation.Error` (enum)
- `Memory.Allocation.Granularity` (typealias)

### Memory_Allocator_Arena

- `Memory.Allocator.Arena` (struct)
- `Memory.Allocator.Arena.Error` (enum)

### Memory_Foreign_Test_Support

- `Memory.Foreign.Census` (class)

### Memory_Inline

- `Memory.Inline` (struct)

### Memory_Small

- `Memory.Small` (struct)

### Memory_Peak_Test_Support

- `Memory.Peak` (enum)

### Memory_Test_Support

- `Memory.Pool.Laws` (enum)
