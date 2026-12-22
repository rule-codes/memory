#if TaggedMemory
    public import Ordinal
    public import Tagged

    extension UnsafeRawBufferPointer {

        @inlinable
        public subscript(
            _ index: Memory.Address
        ) -> UInt8 {
            unsafe self[Int(bitPattern: index)]
        }
    }
#endif
