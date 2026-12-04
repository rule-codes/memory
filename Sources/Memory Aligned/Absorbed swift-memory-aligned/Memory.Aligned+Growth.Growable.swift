#if Growth
    public import Byte
    public import Growth
    public import Index
    public import Memory
    import Ordinal

    extension Memory.Aligned: Growth.Growable {}

    extension Memory.Aligned {

        /// Grows the region to at least `minimum` bytes and keeps its contents.
        @inlinable
        public mutating func reserve(
            minimum: Index<Byte>.Count
        ) throws(Self.Error) {
            guard minimum > count else { return }

            try reallocate(
                to: try growthCapacity(minimum: minimum),
                preserving: true
            )
        }

        @available(*, deprecated, renamed: "reserve(minimum:)")
        @inlinable
        public mutating func ensureCapacity(
            minimum: Index<Byte>.Count
        ) throws(Self.Error) {
            try reserve(minimum: minimum)
        }

        @inlinable
        public mutating func reserve(
            __unchecked: Void = (),
            minimum: Index<Byte>.Count
        ) {
            guard minimum > count else { return }

            do {
                try reallocate(
                    to: try growthCapacity(minimum: minimum),
                    preserving: true
                )
            } catch {
                preconditionFailure("Aligned region reallocation failed: \(error)")
            }
        }

        @available(*, deprecated, renamed: "reserve(__unchecked:minimum:)")
        @inlinable
        public mutating func ensureCapacity(
            __unchecked: Void = (),
            minimum: Index<Byte>.Count
        ) {
            reserve(__unchecked: (), minimum: minimum)
        }

        /// Replaces the region with one of at least `minimum` bytes. The contents are not kept.
        @inlinable
        public mutating func replace(
            minimum: Index<Byte>.Count
        ) throws(Self.Error) {
            guard minimum > count else { return }

            try reallocate(
                to: try growthCapacity(minimum: minimum),
                preserving: false
            )
        }

        @available(*, deprecated, renamed: "replace(minimum:)")
        @inlinable
        public mutating func reserveDiscardingContents(
            minimum: Index<Byte>.Count
        ) throws(Self.Error) {
            try replace(minimum: minimum)
        }

        @usableFromInline
        internal func growthCapacity(minimum: Index<Byte>.Count) throws(Self.Error) -> Index<Byte>.Count {
            do throws(Growth.Policy<Byte>.Error) {
                return Index<Byte>.Count.max(try growth.capacity(from: count), minimum)
            } catch {
                throw .growth(error)
            }
        }

        @usableFromInline
        internal mutating func reallocate(
            to newCapacity: Index<Byte>.Count,
            preserving: Bool
        ) throws(Self.Error) {
            var newRegion = try Memory.Aligned(
                byteCount: newCapacity,
                alignment: alignment,
                growth: growth
            )

            if preserving {
                let bytesToCopy = Int(
                    bitPattern: Index<Byte>.Count.min(count, newCapacity).underlying.rawValue
                )
                unsafe newRegion.withUnsafeMutableBytes { dest in
                    unsafe withUnsafeBytes { src in
                        unsafe dest.copyMemory(
                            from: UnsafeRawBufferPointer(rebasing: src.prefix(bytesToCopy))
                        )
                    }
                }
            }

            self = newRegion
        }
    }
#endif
