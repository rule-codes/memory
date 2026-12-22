#if TaggedMemory
    public import Ordinal
    public import Tagged

    extension UnsafeMutableRawBufferPointer {

        @inlinable
        public subscript(
            _ index: Memory.Address
        ) -> UInt8 {
            get {
                unsafe self[Int(bitPattern: index)]
            }
            nonmutating set {
                unsafe self[Int(bitPattern: index)] = newValue
            }
        }
    }
#endif
