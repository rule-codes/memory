#if TaggedMemory
    public import Cardinal
    public import Property
    public import Tagged

    extension Property
    where Tag == Memory, Base == UnsafeMutableRawPointer {

        @inlinable
        @discardableResult
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this extends the raw pointer itself: initializing, binding and copying memory at an address.
        public func initialize<T>(
            as type: T.Type,
            repeating value: T,
            count: Cardinal
        ) -> UnsafeMutablePointer<T> {
            unsafe base.initializeMemory(
                as: type,
                repeating: value,
                count: Int(clamping: count)
            )
        }

        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this extends the raw pointer itself: initializing, binding and copying memory at an address.
        public func copy(
            from source: UnsafeRawPointer,
            count: Memory.Address.Count
        ) {
            unsafe base.copyMemory(
                from: source,
                byteCount: Int(clamping: count)
            )
        }
    }
#endif
