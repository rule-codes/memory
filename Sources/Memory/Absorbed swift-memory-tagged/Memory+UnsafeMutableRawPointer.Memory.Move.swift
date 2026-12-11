#if TaggedMemory
    public import Cardinal
    public import Property

    extension Memory {

        @frozen public enum Move {}
    }

    extension Property
    where Tag == Memory.Move, Base == UnsafeMutableRawPointer {

        @inlinable
        @discardableResult
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: this extends the raw pointer itself: moving a value into memory at an address.
        public func initialize<T>(
            as type: T.Type,
            from source: UnsafeMutablePointer<T>,
            count: Cardinal
        ) -> UnsafeMutablePointer<T> {
            unsafe base.moveInitializeMemory(
                as: type,
                from: source,
                count: Int(clamping: count)
            )
        }
    }
#endif
