public import Cardinal
public import Tagged

extension Memory.Allocator: __MemoryAllocatorProtocol where Resource: ~Copyable {

    @inlinable
    public mutating func allocate(
        count: Memory.Address.Count,
        alignment: Memory.Alignment
    ) throws(Self.Error) -> Memory.Address {
        guard count <= capacity else {
            throw .insufficientCapacity(requested: count, available: capacity)
        }
        guard alignment.isAligned(base.bitPattern) else {
            throw .misaligned(required: alignment)
        }
        return base
    }

    @inlinable
    public mutating func deallocate(
        _ address: Memory.Address,
        count: Memory.Address.Count,
        alignment: Memory.Alignment
    ) {

    }
}
