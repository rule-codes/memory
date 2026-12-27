#if Growth
    public import Byte
    public import Growth
    public import Index
    public import Memory
    import Ordinal
    public import Span

    extension Memory {

        @safe
        @frozen public struct Aligned: ~Copyable, Sendable {

            @usableFromInline
            let _base: Memory.Address

            public internal(set) var count: Index<Byte>.Count

            public let alignment: Memory.Alignment

            public let growth: Growth.Policy<Byte>

            deinit {
                unsafe bytePointer.deallocate()
            }
        }
    }

    extension Memory.Aligned {

        @inlinable
        var bytePointer: UnsafeMutablePointer<Byte> {
            unsafe UnsafeMutableRawPointer(unchecked: _base).assumingMemoryBound(to: Byte.self)
        }
    }

    extension Memory.Aligned {

        public init(
            byteCount: Index<Byte>.Count,
            alignment: Memory.Alignment,
            growth: Growth.Policy<Byte> = .doubling
        ) throws(Self.Error) {
            guard let raw = unsafe UnsafeMutableRawPointer.allocate(bytes: .max(byteCount.retag(Memory.self), .one), alignment: alignment)
            else { throw .allocationFailed }
            self._base = unsafe Memory.Address(raw)
            self.count = byteCount
            self.alignment = alignment
            self.growth = growth
        }

        public static func zeroed(
            byteCount: Index<Byte>.Count,
            alignment: Memory.Alignment,
            growth: Growth.Policy<Byte> = .doubling
        ) throws(Self.Error) -> Self {
            let buffer = try Self(
                byteCount: byteCount,
                alignment: alignment,
                growth: growth
            )
            unsafe buffer.bytePointer.initialize(repeating: Byte(bitPattern: 0), count: Int(clamping: byteCount.underlying))
            return buffer
        }
    }

    extension Memory.Aligned {

        @inlinable
        public func isAligned(to boundary: Memory.Alignment) -> Bool {
            unsafe boundary.isAligned(UnsafeRawPointer(bytePointer))
        }
    }

    extension Memory.Aligned {

        @inlinable
        public var bytes: Swift.Span<Byte> {
            @_lifetime(borrow self)
            borrowing get {
                let span = unsafe Swift.Span(_unsafeStart: bytePointer, count: Int(bitPattern: count))
                return unsafe _overrideLifetime(span, borrowing: self)
            }
        }

    }

    extension Memory.Aligned {

        public typealias Scalar = Int
    }

    extension Memory.Aligned: Span.`Protocol` {

        public typealias Element = Byte

        @inlinable
        public var span: Swift.Span<Byte> {
            @_lifetime(borrow self)
            borrowing get {
                bytes
            }
        }

        @inlinable
        public var mutableSpan: Span<Byte>.Mutable {
            @_lifetime(&self)
            mutating get {
                let span = unsafe Span<Byte>.Mutable(_unsafeStart: bytePointer, count: Int(bitPattern: count))
                return unsafe _overrideLifetime(span, mutating: &self)
            }
        }
    }
#endif
