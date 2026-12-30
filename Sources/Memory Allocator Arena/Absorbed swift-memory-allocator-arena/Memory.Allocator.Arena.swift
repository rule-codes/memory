#if MemoryAllocatorArena
    public import Memory

    extension Memory.Allocator where Resource: ~Copyable {

        @frozen public struct Arena: ~Copyable {

            @usableFromInline internal var backing: Resource

            @usableFromInline internal var cursor: Memory.Address.Count

            @inlinable
            public init(_ backing: consuming Resource) {
                self.backing = backing
                self.cursor = .zero
            }
        }
    }

    extension Memory.Allocator.Arena where Resource: ~Copyable {

        @inlinable
        public var start: Memory.Address { backing.base }

        @inlinable
        public var capacity: Memory.Address.Count { backing.capacity }

        @inlinable
        public var allocated: Memory.Address.Count { cursor }

        @inlinable
        public var remaining: Memory.Address.Count {
            capacity.subtract.saturating(cursor)
        }
    }

    extension Memory.Allocator.Arena where Resource: ~Copyable {

        @inlinable
        public mutating func reset() {
            cursor = .zero
        }
    }

    extension Memory.Allocator.Arena: Sendable where Resource: ~Copyable & Sendable {}

    extension Memory.Allocator.Arena: Swift.Equatable where Resource: Swift.Equatable {}
    extension Memory.Allocator.Arena: Swift.Hashable where Resource: Swift.Hashable {}
#endif
