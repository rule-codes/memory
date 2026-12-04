#if Growth
    public import Byte
    public import Growth
    public import Index
    public import Memory
    import Ordinal
    public import Span

    extension Memory {

        @safe
        public struct Aligned: ~Copyable, @unsafe @unchecked Sendable {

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

        @available(*, deprecated, renamed: "growth")
        public var growthPolicy: Growth.Policy<Byte> { growth }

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

        @available(*, deprecated, renamed: "init(byteCount:alignment:growth:)")
        public init(
            byteCount: Index<Byte>.Count,
            alignment: Memory.Alignment,
            growthPolicy: Growth.Policy<Byte>
        ) throws(Self.Error) {
            try self.init(byteCount: byteCount, alignment: alignment, growth: growthPolicy)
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

        @available(*, deprecated, renamed: "zeroed(byteCount:alignment:growth:)")
        public static func zeroed(
            byteCount: Index<Byte>.Count,
            alignment: Memory.Alignment,
            growthPolicy: Growth.Policy<Byte>
        ) throws(Self.Error) -> Self {
            try zeroed(byteCount: byteCount, alignment: alignment, growth: growthPolicy)
        }
    }

    extension Memory.Aligned {

        @unsafe
        @inlinable
        public func withUnsafeBytes<R, E: Swift.Error>(
            _ body: (UnsafeRawBufferPointer) throws(E) -> R
        ) throws(E) -> R {
            try unsafe body(UnsafeRawBufferPointer(start: UnsafeRawPointer(bytePointer), count: count))
        }

        @unsafe
        @inlinable
        public mutating func withUnsafeMutableBytes<R, E: Swift.Error>(
            _ body: (UnsafeMutableRawBufferPointer) throws(E) -> R
        ) throws(E) -> R {
            try unsafe body(
                UnsafeMutableRawBufferPointer(start: UnsafeMutableRawPointer(bytePointer), count: count)
            )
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
                unsafe Swift.Span(_unsafeStart: bytePointer, count: count)
            }
        }

    }

    extension Memory.Aligned {

        @inlinable
        public func withSpan<R, E: Swift.Error>(
            _ body: (Span.Raw) throws(E) -> R
        ) throws(E) -> R {
            let span: Span.Raw = unsafe .init(_unsafeStart: UnsafeRawPointer(bytePointer), byteCount: count)
            return try body(span)
        }

        @available(*, deprecated, renamed: "withSpan(_:)")
        @inlinable
        public func withRawSpan<R, E: Swift.Error>(
            _ body: (Span.Raw) throws(E) -> R
        ) throws(E) -> R {
            try withSpan(body)
        }

        @inlinable
        public mutating func withMutableSpan<R, E: Swift.Error>(
            _ body: (inout Span.Raw.Mutable) throws(E) -> R
        ) throws(E) -> R {
            var span: Span.Raw.Mutable = unsafe .init(
                _unsafeStart: UnsafeMutableRawPointer(bytePointer),
                byteCount: count
            )
            return try body(&span)
        }

        @available(*, deprecated, renamed: "withMutableSpan(_:)")
        @inlinable
        public mutating func withMutableRawSpan<R, E: Swift.Error>(
            _ body: (inout Span.Raw.Mutable) throws(E) -> R
        ) throws(E) -> R {
            try withMutableSpan(body)
        }
    }

    extension Memory.Aligned {

        public enum Space {}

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
                unsafe Span<Byte>.Mutable(_unsafeStart: bytePointer, count: count)
            }
        }

        @available(*, deprecated, renamed: "mutableSpan")
        @inlinable
        public var mutableBytes: Span<Byte>.Mutable {
            @_lifetime(&self)
            mutating get {
                mutableSpan
            }
        }

        @unsafe
        @inlinable
        public func withUnsafeBufferPointer<R, E: Swift.Error>(
            _ body: (UnsafeBufferPointer<Byte>) throws(E) -> R
        ) throws(E) -> R {
            try unsafe body(UnsafeBufferPointer(start: bytePointer, count: count))
        }

        @unsafe
        @inlinable
        public mutating func withUnsafeMutableBufferPointer<R, E: Swift.Error>(
            _ body: (UnsafeMutableBufferPointer<Byte>) throws(E) -> R
        ) throws(E) -> R {
            try unsafe body(UnsafeMutableBufferPointer(start: bytePointer, count: count))
        }
    }
#endif

#if Growth
    public import Index
    import Ordinal

    extension Memory.Aligned {

        @inlinable
        public subscript(index: Index<Byte>) -> Byte {
            get {
                precondition(index < count, "index out of bounds")
                return unsafe bytePointer[Int(bitPattern: index)]
            }
            set {
                precondition(index < count, "index out of bounds")
                unsafe bytePointer[Int(bitPattern: index)] = newValue
            }
        }
    }

    extension Memory.Aligned {

        @inlinable
        public mutating func copy(
            from source: Swift.Span<Byte>,
            at index: Index<Byte> = .zero
        ) {
            let offset = Int(bitPattern: index)
            precondition(offset + source.count <= Int(bitPattern: count))
            unsafe withUnsafeMutableBufferPointer { dest in
                source.withUnsafeBufferPointer { src in
                    guard let destBase = dest.baseAddress else { return }
                    guard let srcBase = src.baseAddress else { return }
                    unsafe destBase.advanced(by: offset)
                        .update(from: srcBase, count: src.count)
                }
            }
        }

        @available(*, deprecated, message: "rewrite: copy(from: $0, at: Index<Byte>(Ordinal(UInt(bitPattern: $1))))")
        @inlinable
        public mutating func copy(
            from source: Swift.Span<Byte>,
            at offset: Int
        ) {
            copy(from: source, at: Index<Byte>(Ordinal(UInt(bitPattern: offset))))
        }

        @inlinable
        public mutating func copy(
            from source: UnsafeRawBufferPointer,
            at index: Index<Byte> = .zero
        ) {
            let offset = Int(bitPattern: index)
            precondition(offset + source.count <= Int(bitPattern: count))
            unsafe withUnsafeMutableBytes { dest in
                guard let destBase = dest.baseAddress else { return }
                guard let srcBase = source.baseAddress else { return }
                unsafe destBase.advanced(by: offset)
                    .copyMemory(from: srcBase, byteCount: source.count)
            }
        }

        @available(*, deprecated, message: "rewrite: copy(from: $0, at: Index<Byte>(Ordinal(UInt(bitPattern: $1))))")
        @inlinable
        public mutating func copy(
            from source: UnsafeRawBufferPointer,
            at offset: Int
        ) {
            unsafe copy(from: source, at: Index<Byte>(Ordinal(UInt(bitPattern: offset))))
        }
    }

    extension Memory.Aligned {

        @inlinable
        public mutating func zero() {
            unsafe withUnsafeMutableBytes { buffer in
                _ = unsafe buffer.baseAddress?.initializeMemory(
                    as: Byte.self,
                    repeating: Byte(bitPattern: 0),
                    count: buffer.count
                )
            }
        }

        @inlinable
        public mutating func zero(range: Swift.Range<Int>) {
            precondition(range.lowerBound >= 0 && range.upperBound <= Int(bitPattern: count))
            unsafe withUnsafeMutableBytes { buffer in
                guard let base = buffer.baseAddress else { return }
                let start = unsafe base.advanced(by: range.lowerBound)
                unsafe start.initializeMemory(as: Byte.self, repeating: Byte(bitPattern: 0), count: range.count)
            }
        }

        @inlinable
        public mutating func zero(from index: Index<Byte>) {
            let offset = Int(bitPattern: index)
            let size = Int(bitPattern: count)
            precondition(offset <= size)
            zero(range: offset..<size)
        }

        @available(*, deprecated, message: "rewrite: zero(from: Index<Byte>(Ordinal(UInt(bitPattern: $0))))")
        @inlinable
        public mutating func zero(from offset: Int) {
            zero(from: Index<Byte>(Ordinal(UInt(bitPattern: offset))))
        }
    }
#endif

#if Growth
    public import Index
    import Ordinal

    extension Memory.Aligned {

        @inlinable
        public subscript(range: Swift.Range<Int>) -> Swift.Span<Byte> {
            @_lifetime(borrow self)
            borrowing get {
                bytes.extracting(range)
            }
        }

        @inlinable
        public subscript(range: PartialRangeFrom<Int>) -> Swift.Span<Byte> {
            @_lifetime(borrow self)
            borrowing get {
                bytes.extracting(range.lowerBound..<Int(bitPattern: count))
            }
        }

        @inlinable
        public subscript(range: PartialRangeUpTo<Int>) -> Swift.Span<Byte> {
            @_lifetime(borrow self)
            borrowing get {
                bytes.extracting(0..<range.upperBound)
            }
        }

        @inlinable
        public subscript(range: PartialRangeThrough<Int>) -> Swift.Span<Byte> {
            @_lifetime(borrow self)
            borrowing get {
                bytes.extracting(0...range.upperBound)
            }
        }
    }
#endif
