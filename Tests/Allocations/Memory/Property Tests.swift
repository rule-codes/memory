#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Memory
    import Property
    import Tagged
    import Testing

    extension Allocations {
        @Test
        func `Memory.Alignment.align.up(_:) makes no allocation`() {
            let value = Counted(Cardinal(UInt(10)))
            Self.record("Property.up(_:)", expected: 0) {
                Benchmark.consume(Memory.Alignment.`8`.align.up(value))
            }
        }

        @Test
        func `Memory.Alignment.align.down(_:) makes no allocation`() {
            let value = Counted(Cardinal(UInt(10)))
            Self.record("Property.down(_:)", expected: 0) {
                Benchmark.consume(Memory.Alignment.`8`.align.down(value))
            }
        }

        @Test
        func `UnsafeMutableRawPointer.memory makes no allocation`() {
            let start = unsafe Self.start
            Self.record("UnsafeMutableRawPointer.memory", expected: 0) {
                Benchmark.consume(unsafe start.memory)
            }
        }

        @Test
        func `UnsafeMutableRawPointer.allocate(count:alignment:) makes its one allocation`() {
            Self.record("UnsafeMutableRawPointer.allocate(count:alignment:)", expected: 1) {
                let pointer = unsafe UnsafeMutableRawPointer.allocate(count: Self.count, alignment: .`16`)
                Benchmark.consume(unsafe pointer)
                unsafe pointer.deallocate()
            }
        }

        @Test
        func `memory.initialize(as:repeating:count:) makes no allocation`() {
            let start = unsafe Self.start
            Self.record("Property.initialize(as:repeating:count:)", expected: 0) {
                Benchmark.consume(unsafe start.memory.initialize(as: Int.self, repeating: 7, count: Cardinal(4)))
            }
        }

        @Test
        func `memory.initialize(as:from:count:) from a pointer makes no allocation`() {
            let start = unsafe Self.start
            let source = unsafe UnsafePointer(Self.integers)
            Self.record("Property.initialize(as: T.Type, from: UnsafePointer<T>, count: Cardinal)", expected: 0) {
                Benchmark.consume(unsafe start.memory.initialize(as: Int.self, from: source, count: Cardinal(4)))
            }
        }

        @Test
        func `memory.move.initialize(as:from:count:) makes no allocation`() {
            let start = unsafe Self.start
            let source = unsafe Self.integers
            Self.record("Property.initialize(as: T.Type, from: UnsafeMutablePointer<T>, count: Cardinal)", expected: 0) {
                Benchmark.consume(unsafe start.memory.move.initialize(as: Int.self, from: source, count: Cardinal(4)))
            }
        }

        @Test
        func `memory.bind(to:capacity:) makes no allocation`() {
            let start = unsafe Self.start
            Self.record("Property.bind(to:capacity:)", expected: 0) {
                Benchmark.consume(unsafe start.memory.bind(to: Int.self, capacity: Cardinal(4)))
            }
        }

        @Test
        func `memory.copy(from:count:) makes no allocation`() {
            let start = unsafe Self.start
            let source = unsafe UnsafeRawPointer(Self.integers)
            let count = Memory.Address.Count(UInt(32))
            Self.record("Property.copy(from:count:)", expected: 0) {
                unsafe start.memory.copy(from: source, count: count)
            }
        }

        @Test
        func `memory.move makes no allocation`() {
            let start = unsafe Self.start
            Self.record("Property.move", expected: 0) {
                Benchmark.consume(unsafe start.memory.move)
            }
        }

        @Test
        func `UnsafeMutableRawBufferPointer subscript by address makes no allocation`() {
            let buffer = unsafe Self.buffer
            let index = Memory.Address(_unchecked: .zero)
            Self.record("UnsafeMutableRawBufferPointer.subscript(_:)", expected: 0) {
                Benchmark.consume(unsafe buffer[index])
            }
        }

        @Test
        func `UnsafeRawBufferPointer subscript by address makes no allocation`() {
            let buffer = unsafe UnsafeRawBufferPointer(Self.buffer)
            let index = Memory.Address(_unchecked: .zero)
            Self.record("UnsafeRawBufferPointer.subscript(_:)", expected: 0) {
                Benchmark.consume(unsafe buffer[index])
            }
        }
    }
#endif
