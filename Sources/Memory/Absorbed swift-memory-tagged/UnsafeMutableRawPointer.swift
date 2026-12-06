#if TaggedMemory
    public import Cardinal
    public import Property
    public import Tagged

    extension UnsafeMutableRawPointer {

        @inlinable
        public var memory: Property<Memory, Self> {
            unsafe Property<Memory, Self>(self)
        }

        @inlinable
        public static func allocate(
            count: Memory.Address.Count,
            alignment: Memory.Alignment
        ) -> Self {
            Self.allocate(
                byteCount: Int(clamping: count),
                alignment: alignment.magnitude()
            )
        }
    }
#endif
