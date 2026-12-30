extension Memory {

    @frozen public struct Allocator<Resource: ~Copyable & Memory.Region>: ~Copyable {

        @usableFromInline
        internal var resource: Resource

        @inlinable
        public init(_ resource: consuming Resource) {
            self.resource = resource
        }
    }
}

extension Memory.Allocator: Memory.Region where Resource: ~Copyable {

    @inlinable
    public var base: Memory.Address { resource.base }

    @unsafe
    @inlinable
    public var pointer: UnsafeMutableRawPointer { unsafe resource.pointer }

    @inlinable
    public var capacity: Memory.Address.Count { resource.capacity }
}

extension Memory.Allocator: Sendable where Resource: ~Copyable & Sendable {}

extension Memory.Allocator: Swift.Equatable where Resource: Swift.Equatable {}
extension Memory.Allocator: Swift.Hashable where Resource: Swift.Hashable {}
