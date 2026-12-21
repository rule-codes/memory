#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Memory
    import Tagged
    import Testing

    extension Allocations {
        @Test
        func `Memory.Heap.init(byteCount:alignment:) makes its one allocation`() {
            Self.record("Memory.Heap.init(byteCount:alignment:)", expected: 1) {
                let heap = Memory.Heap(byteCount: Self.count, alignment: .`16`)
                Benchmark.consume(heap)
            }
        }

        @Test
        func `Memory.Heap.init(adopting:capacity:) makes no allocation`() {
            let start = unsafe Self.start
            Self.record("Memory.Heap.init(adopting:capacity:)", expected: 0) {
                let heap = unsafe Memory.Heap(adopting: start, capacity: Self.count)
                Benchmark.consume(unsafe heap.take())
            }
        }

        @Test
        func `Memory.Heap.take() makes no allocation`() {
            let start = unsafe Self.start
            Self.record("Memory.Heap.take()", expected: 0) {
                let heap = unsafe Memory.Heap(adopting: start, capacity: Self.count)
                Benchmark.consume(unsafe heap.take())
            }
        }

        @Test
        func `Memory.Heap.base makes no allocation`() {
            let heap = Memory.Heap(byteCount: Self.count, alignment: .`16`)
            Self.record("Memory.Heap.base", expected: 0) {
                Benchmark.consume(heap.base)
            }
        }

        @Test
        func `Memory.Heap.capacity makes no allocation`() {
            let heap = Memory.Heap(byteCount: Self.count, alignment: .`16`)
            Self.record("Memory.Heap.capacity", expected: 0) {
                Benchmark.consume(heap.capacity)
            }
        }

        @Test
        func `Memory.Heap.bytes makes no allocation`() {
            let heap = Memory.Heap(byteCount: Self.count, alignment: .`16`)
            Self.record("Memory.Heap.bytes", expected: 0) {
                Benchmark.consume(heap.bytes.byteCount)
            }
        }
    }
#endif
