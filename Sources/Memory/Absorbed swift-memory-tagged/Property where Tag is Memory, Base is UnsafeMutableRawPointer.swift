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
        @discardableResult
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this extends the raw pointer itself: initializing, binding and copying memory at an address.
        public func initialize<T>(
            as type: T.Type,
            from source: UnsafePointer<T>,
            count: Cardinal
        ) -> UnsafeMutablePointer<T> {
            unsafe base.initializeMemory(
                as: type,
                from: source,
                count: Int(clamping: count)
            )
        }

        @inlinable
        @discardableResult
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this extends the raw pointer itself: initializing, binding and copying memory at an address.
        public func bind<T: ~Copyable>(
            to type: T.Type,
            capacity: Cardinal
        ) -> UnsafeMutablePointer<T> {
            unsafe base.bindMemory(to: type, capacity: Int(clamping: capacity))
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

        @inlinable
        public var move: Property<Memory.Move, Base> {
            unsafe Property<Memory.Move, Base>(base)
        }
    }
#endif
