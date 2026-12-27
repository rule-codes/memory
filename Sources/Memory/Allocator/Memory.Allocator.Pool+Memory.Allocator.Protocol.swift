public import Cardinal
public import Tagged

extension Memory.Allocator.Pool: Memory.Allocator.`Protocol` where Resource: ~Copyable {

    @inlinable
    public mutating func allocate(
        count: Memory.Address.Count,
        alignment: Memory.Alignment
    ) throws(Error) -> Memory.Address {

        let slot = Memory.Address.Count(UInt(bitPattern: _slotStride))
        guard count <= slot else {
            throw .requestExceedsSlot(requested: count, slot: slot)
        }
        guard alignment.shift <= _slotAlignment.shift else {
            throw .alignmentExceedsSlot(requested: alignment, slot: _slotAlignment)
        }

        return try _address(at: allocate())
    }

    @inlinable
    public mutating func deallocate(
        _ address: Memory.Address,
        count: Memory.Address.Count,
        alignment: Memory.Alignment
    ) {

        do throws(Error) {
            guard let pointer = unsafe UnsafeMutableRawPointer(address) else { return }
            unsafe try deallocate(pointer)
        } catch {

        }
    }
}
