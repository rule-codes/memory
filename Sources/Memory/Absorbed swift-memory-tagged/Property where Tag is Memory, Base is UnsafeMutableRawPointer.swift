#if TaggedMemory
    public import Cardinal
    public import Property

    extension Property
    where Tag == Memory, Base == UnsafeMutableRawPointer {

        @unsafe
        @inlinable
        @discardableResult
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

        @unsafe
        @inlinable
        public func copy(from source: RawSpan) {
            source.withUnsafeBytes { bytes in
                guard let start = bytes.baseAddress else { return }
                unsafe base.copyMemory(from: start, byteCount: bytes.count)
            }
        }
    }
#endif
