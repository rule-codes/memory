#if TaggedMemory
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
        ) -> Self? {
            unsafe allocate(bytes: count, alignment: alignment)
        }
    }
#endif
