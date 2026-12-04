public protocol __MemoryAllocatableProtocol: Memory.Region, ~Copyable {

    consuming func allocator() -> Memory.Allocator<Self>
}

extension __MemoryAllocatableProtocol where Self: ~Copyable {

    @inlinable
    public consuming func allocator() -> Memory.Allocator<Self> {
        Memory.Allocator(self)
    }

    @available(*, deprecated, renamed: "allocator()")
    @inlinable
    public consuming func makeAllocator() -> Memory.Allocator<Self> {
        allocator()
    }
}

extension Memory {

    public typealias Allocatable = __MemoryAllocatableProtocol
}
