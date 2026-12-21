#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Memory
    import Memory_Small
    import Tagged
    import Testing

    extension Allocations {
        @Test
        func `Memory.Small.init() makes no allocation`() {
            Self.record("Memory.Small.init()", expected: 0) {
                Benchmark.consume(Memory.Small<64>())
            }
        }

        @Test
        func `Memory.Small.init(byteCount:alignment:) makes no allocation within its inline capacity`() {
            let count = Memory.Address.Count(UInt(32))
            Self.record("Memory.Small.init(byteCount:alignment:)", expected: 0) {
                Benchmark.consume(Memory.Small<64>(byteCount: count, alignment: .`8`))
            }
        }

        @Test
        func `Memory.Small.base makes no allocation`() {
            let small = Memory.Small<64>()
            Self.record("Memory.Small.base", expected: 0) {
                Benchmark.consume(small.base)
            }
        }

        @Test
        func `Memory.Small.capacity makes no allocation`() {
            let small = Memory.Small<64>()
            Self.record("Memory.Small.capacity", expected: 0) {
                Benchmark.consume(small.capacity)
            }
        }

        @Test
        func `Memory.Small.isSpilled makes no allocation`() {
            let small = Memory.Small<64>()
            Self.record("Memory.Small.isSpilled", expected: 0) {
                Benchmark.consume(small.isSpilled)
            }
        }
    }
#endif
