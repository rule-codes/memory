#if Foreign
    extension Memory.Foreign: Memory.Region {

        @inlinable
        public var base: Memory.Address {
            guard let base = unsafe _region.baseAddress else {
                return Memory.Address(_unchecked: Ordinal(1))
            }
            return unsafe Memory.Address(base)
        }

        @unsafe
        @inlinable
        public var pointer: UnsafeMutableRawPointer {
            unsafe UnsafeMutableRawPointer(unchecked: base)
        }

        @inlinable
        public var capacity: Memory.Address.Count {
            Memory.Address.Count(UInt(bitPattern: unsafe _region.count))
        }
    }
#endif
