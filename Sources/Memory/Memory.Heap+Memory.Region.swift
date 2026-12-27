public import Cardinal
public import Ordinal
public import Tagged

extension Memory.Heap {

    @inlinable
    public init(byteCount: Memory.Address.Count, alignment: Memory.Alignment) {
        let raw =
            unsafe byteCount == .zero
            ? UnsafeMutableRawPointer(bitPattern: UInt(1) << alignment.shift.bits)
            : UnsafeMutableRawPointer.allocate(bytes: byteCount, alignment: alignment)
        guard let raw = unsafe raw else {
            preconditionFailure("Memory.Heap cannot allocate \(byteCount) bytes aligned to \(alignment)")
        }
        unsafe self._base = Memory.Address(raw)
        self._capacity = Extent(clamping: byteCount)
    }
}

extension Memory.Heap: Memory.Region {

    @inlinable
    public var base: Memory.Address {
        _base
    }

    @unsafe
    @inlinable
    public var pointer: UnsafeMutableRawPointer {
        unsafe _pointer
    }

    @inlinable
    public var capacity: Memory.Address.Count {
        _capacity.count
    }
}
