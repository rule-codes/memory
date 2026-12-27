#if Growth
    public import Byte
    public import Growth
    public import Index
    public import Memory
    import Ordinal
    public import Span

    extension Memory {

        @safe
        // SAFETY: an Aligned is ~Copyable and is the one owner of its allocation, so the pointer moves with it.
        @frozen public struct Aligned: ~Copyable, @unchecked Sendable {

            @usableFromInline
            var bytePointer: UnsafeMutablePointer<Byte>

            public internal(set) var count: Index<Byte>.Count

            public let alignment: Memory.Alignment

            public let growth: Growth.Policy<Byte>

            deinit {
                unsafe bytePointer.deallocate()
            }
        }
    }

    extension Memory.Aligned {

        public init(
            byteCount: Index<Byte>.Count,
            alignment: Memory.Alignment,
            growth: Growth.Policy<Byte> = .doubling
        ) throws(Self.Error) {
            let alignmentMagnitude: Int = alignment.magnitude()

            if byteCount == .zero {
                let raw = UnsafeMutableRawPointer.allocate(
                    byteCount: 1,
                    alignment: alignmentMagnitude
                )
                unsafe self.bytePointer = raw.bindMemory(to: Byte.self, capacity: 1)
                self.count = .zero
                self.alignment = alignment
                self.growth = growth
                return
            }

            let size = Int(bitPattern: byteCount)

            let raw = UnsafeMutableRawPointer.allocate(
                byteCount: size,
                alignment: alignmentMagnitude
            )
            unsafe self.bytePointer = raw.bindMemory(to: Byte.self, capacity: size)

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
            unsafe buffer.bytePointer.initialize(repeating: Byte(bitPattern: 0), count: Int(bitPattern: byteCount))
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
                unsafe Swift.Span(_unsafeStart: bytePointer, count: Int(bitPattern: count))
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
                unsafe Span<Byte>.Mutable(_unsafeStart: bytePointer, count: Int(bitPattern: count))
            }
        }
    }
#endif
