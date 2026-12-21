#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Memory
    import Testing

    extension Allocations {
        @Test
        func `Memory.Foreign.init(adopting:finalizer:) makes no allocation`() {
            let buffer = unsafe Self.buffer
            Self.record("Memory.Foreign.init(adopting:finalizer:)", expected: 0) {
                let foreign = unsafe Memory.Foreign(adopting: buffer) { _ in }
                Benchmark.consume(foreign)
            }
        }

        @Test
        func `Memory.Foreign.take() makes no allocation`() {
            Self.record("Memory.Foreign.take()", expected: 0) {
                let foreign = Self.foreign()
                Benchmark.consume(unsafe foreign.take().region)
            }
        }

        @Test
        func `Memory.Foreign.base makes no allocation`() {
            let foreign = Self.foreign()
            Self.record("Memory.Foreign.base", expected: 0) {
                Benchmark.consume(foreign.base)
            }
        }

        @Test
        func `Memory.Foreign.capacity makes no allocation`() {
            let foreign = Self.foreign()
            Self.record("Memory.Foreign.capacity", expected: 0) {
                Benchmark.consume(foreign.capacity)
            }
        }
    }
#endif
