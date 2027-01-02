#if Growth
    public import Byte
    public import Growth
    public import Index
    public import Memory
    import Ordinal
    public import Span

    extension Memory {

        @safe
        @frozen public struct Aligned: ~Copyable {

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

    extension Memory.Aligned {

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
            let newRegion = try Memory.Aligned(
                byteCount: newCapacity,
                alignment: alignment,
                growth: growth
            )

            if preserving {
                let bytesToCopy = Int(clamping: Index<Byte>.Count.min(count, newCapacity).underlying)
                unsafe newRegion.bytePointer.initialize(from: bytePointer, count: bytesToCopy)
            }

            self = newRegion
        }
    }
#endif
