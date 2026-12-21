#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Memory
    import Memory_Inline
    import Testing

    extension Allocations {
        @Test
        func `Memory.Inline.init() makes no allocation`() {
            Self.record("Memory.Inline.init()", expected: 0) {
                Benchmark.consume(Memory.Inline<64>())
            }
        }

        @Test
        func `Memory.Inline.base makes no allocation`() {
            let inline = Memory.Inline<64>()
            Self.record("Memory.Inline.base", expected: 0) {
                Benchmark.consume(inline.base)
            }
        }

        @Test
        func `Memory.Inline.capacity makes no allocation`() {
            let inline = Memory.Inline<64>()
            Self.record("Memory.Inline.capacity", expected: 0) {
                Benchmark.consume(inline.capacity)
            }
        }
    }
#endif
