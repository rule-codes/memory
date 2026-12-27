#if MemoryInline
    import Cardinal
    import Memory
    import Tagged
    import Testing

    @testable import Memory_Inline

    @Suite(.serialized)
    struct `Memory.Inline Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }

    extension Memory.Inline where n == -1 {
        fileprivate static func belowZero() -> Self { Self() }
    }

    extension `Memory.Inline Tests`.Unit {
        @Test func `capacity equals the value generic byte count`() {
            let inline = Memory.Inline<256>()
            let cap = inline.capacity
            #expect(cap.underlying.rawValue == 256)
        }

        @Test func `capacity tracks distinct instantiations`() {
            let a = Memory.Inline<16>()
            let b = Memory.Inline<4096>()
            #expect(a.capacity.underlying.rawValue == 16)
            #expect(b.capacity.underlying.rawValue == 4096)
        }

        @Test func `a type of a negative byte count is an empty region`() {
            let inline = Memory.Inline.belowZero()
            #expect(inline.capacity == .zero)
        }

        @Test func `base is reachable and stable across reads`() {
            let inline = Memory.Inline<128>()
            let first = inline.base
            let second = inline.base
            #expect(first == second)
        }

        @Test func `the pointer is the base address`() {
            let inline = Memory.Inline<128>()
            #expect(unsafe Memory.Address(inline.pointer) == inline.base)
        }

        @Test func `conforms Memory Region generically`() {
            func capacity<R: Memory.Region & ~Copyable>(_ region: borrowing R) -> Memory.Address.Count {
                region.capacity
            }
            let inline = Memory.Inline<64>()
            #expect(capacity(inline).underlying.rawValue == 64)
        }

        @Test func `drop does not crash`() {
            do {
                let inline = Memory.Inline<512>()
                #expect(inline.capacity.underlying.rawValue == 512)
                _ = inline.base
            }

        }
    }
#endif
