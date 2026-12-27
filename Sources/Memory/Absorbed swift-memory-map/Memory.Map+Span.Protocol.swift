#if Map
    public import Byte
    public import Span

    extension Memory.Map: Span.`Protocol` {

        public typealias Element = Byte

        @inlinable
        public var span: Swift::Span<Byte> {
            @_lifetime(borrow self)
            borrowing get {
                guard let region, let base = unsafe region.base.pointer,
                    let count = Int(exactly: length.underlying)
                else { return Swift::Span() }
                let start = unsafe (base + Int(bitPattern: offset))
                    .assumingMemoryBound(to: Byte.self)
                let s = unsafe Swift::Span(_unsafeStart: start, count: count)
                return unsafe _overrideLifetime(s, borrowing: self)
            }
        }
    }
#endif
