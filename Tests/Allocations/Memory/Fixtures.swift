#if (os(macOS) || os(Linux)) && !DEBUG
    import Cardinal
    import Carrier
    import Memory
    import Ordinal
    import Sequence
    import Span
    import Tagged
    import Testing

    extension Allocations {
        // SAFETY: allocated once and never freed; the serialized counted calls are its only users.
        nonisolated(unsafe) static let buffer = UnsafeMutableRawBufferPointer.allocate(
            byteCount: 256,
            alignment: 16
        )

        // SAFETY: allocated once and never freed; the serialized counted calls are its only users.

        // SAFETY: allocated once and never freed; the serialized counted calls are its only users.
        nonisolated(unsafe) static let integers: UnsafeMutablePointer<Int> = {
            let pointer = UnsafeMutablePointer<Int>.allocate(capacity: 8)
            unsafe pointer.initialize(repeating: 0, count: 8)
            return unsafe pointer
        }()

        static var start: UnsafeMutableRawPointer { unsafe Self.buffer.baseAddress! }

        static let address = unsafe Memory.Address(Self.start)

        static let count = Memory.Address.Count(UInt(256))

        static func foreign() -> Memory.Foreign {
            unsafe Memory.Foreign(adopting: Self.buffer) { _ in }
        }
    }

    struct Fixed: Memory.Allocatable {
        var base: Memory.Address { Allocations.address }
        var capacity: Memory.Address.Count { Allocations.count }
    }

    struct Counted: Carrier.`Protocol` {
        typealias Domain = Never

        let underlying: Cardinal

        init(_ underlying: Cardinal) {
            self.underlying = underlying
        }
    }

    @safe
    struct Integers: ~Copyable {}

    extension Integers: Span.`Protocol` {
        var span: Swift::Span<Int> {
            @_lifetime(borrow self)
            borrowing get {
                let span = unsafe Swift::Span(_unsafeStart: UnsafePointer(Allocations.integers), count: 8)
                return unsafe _overrideLifetime(span, borrowing: self)
            }
        }

        func withUnsafeBufferPointer<R, E: Swift::Error>(
            _ body: (UnsafeBufferPointer<Int>) throws(E) -> R
        ) throws(E) -> R {
            try unsafe body(UnsafeBufferPointer(start: Allocations.integers, count: 8))
        }
    }

    extension Integers: Sequenceable {}
#endif
