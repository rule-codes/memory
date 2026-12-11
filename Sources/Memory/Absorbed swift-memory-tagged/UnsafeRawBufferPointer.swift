#if TaggedMemory
    public import Cardinal
    public import Ordinal
    public import Tagged

    extension UnsafeRawBufferPointer {

        @inlinable
        @_disfavoredOverload
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this extends the standard library's buffer pointer itself, to build one from a typed address and count.
        public init(
            start: UnsafeRawPointer?,
            count: Memory.Address.Count
        ) {
            unsafe self.init(
                start: start,
                count: Int(clamping: count)
            )
        }

        @inlinable
        public subscript(
            _ index: Memory.Address
        ) -> UInt8 {
            unsafe self[Int(bitPattern: index)]
        }
    }
#endif
