#if TaggedMemory
    public import Cardinal
    public import Ordinal
    public import Tagged

    extension UnsafeMutableRawBufferPointer {

        @inlinable
        @_disfavoredOverload
        public init(
            start: UnsafeMutableRawPointer?,
            count: Memory.Address.Count
        ) {
            unsafe self.init(
                start: start,
                count: Int(clamping: count)
            )
        }

        @inlinable
        @_disfavoredOverload
        public static func allocate(
            count: Memory.Address.Count,
            alignment: Memory.Alignment
        ) -> Self {
            Self.allocate(
                byteCount: Int(clamping: count),
                alignment: alignment.magnitude()
            )
        }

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
