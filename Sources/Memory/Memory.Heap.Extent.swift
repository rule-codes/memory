import Cardinal
public import Tagged

extension Memory.Heap {

    @usableFromInline
    @frozen
    internal struct Extent: Sendable {

        #if _pointerBitWidth(_64)
            @usableFromInline
            internal let low: UInt32

            @usableFromInline
            internal let middle: UInt16
        #else
            @usableFromInline
            internal let low: UInt16
        #endif

        @usableFromInline
        internal let high: UInt8

        @usableFromInline
        internal let top: Top
    }
}

extension Memory.Heap.Extent {

    // SAFETY: the parts fill an Int from its lowest byte up, and a clear sign bit leaves Top one of its cases.
    @inlinable
    internal init(clamping count: Memory.Address.Count) {
        self = unsafe unsafeBitCast(Int(clamping: count.underlying), to: Self.self)
    }

    // SAFETY: the parts fill an Int from its lowest byte up.
    @inlinable
    internal var bytes: Int {
        unsafe unsafeBitCast(self, to: Int.self)
    }

    @inlinable
    internal var count: Memory.Address.Count {
        Memory.Address.Count(UInt(bitPattern: bytes))
    }
}
