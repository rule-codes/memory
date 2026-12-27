#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Memory
    import Memory_Allocator_Arena
    import Tagged
    import Testing

    extension Allocations {
        typealias Arena = Memory.Allocator<Memory.Foreign>.Arena

        static let address = unsafe Memory.Address(UnsafeMutableRawPointer.allocate(byteCount: 256, alignment: 16))

        static var buffer: UnsafeMutableRawBufferPointer {
            unsafe UnsafeMutableRawBufferPointer(start: UnsafeMutableRawPointer(unchecked: Self.address), count: 256)
        }

        static let slot = Memory.Address.Count(UInt(16))

        static func arena() -> Arena {
            Arena(unsafe Memory.Foreign(adopting: Self.buffer) { _ in })
        }

        @Test
        func `Memory.Allocator.Arena.init(_:) makes no allocation`() {
            Self.record("Memory.Allocator.Arena.init(_:)", expected: 0) {
                Benchmark.consume(Self.arena())
            }
        }

        @Test
        func `Memory.Allocator.Arena.start makes no allocation`() {
            let arena = Self.arena()
            Self.record("Memory.Allocator.Arena.start", expected: 0) {
                Benchmark.consume(arena.start)
            }
        }

        @Test
        func `Memory.Allocator.Arena.capacity makes no allocation`() {
            let arena = Self.arena()
            Self.record("Memory.Allocator.Arena.capacity", expected: 0) {
                Benchmark.consume(arena.capacity)
            }
        }

        @Test
        func `Memory.Allocator.Arena.allocated makes no allocation`() {
            let arena = Self.arena()
            Self.record("Memory.Allocator.Arena.allocated", expected: 0) {
                Benchmark.consume(arena.allocated)
            }
        }

        @Test
        func `Memory.Allocator.Arena.remaining makes no allocation`() {
            let arena = Self.arena()
            Self.record("Memory.Allocator.Arena.remaining", expected: 0) {
                Benchmark.consume(arena.remaining)
            }
        }

        @Test
        func `Memory.Allocator.Arena.reset() makes no allocation`() {
            var arena = Self.arena()
            Self.record("Memory.Allocator.Arena.reset()", expected: 0) {
                arena.reset()
            }
        }

        @Test
        func `Memory.Allocator.Arena.allocate(count:alignment:) makes no allocation`() {
            var arena = Self.arena()
            Self.record("Memory.Allocator.Arena.allocate(count:alignment:)", expected: 0) {
                arena.reset()
                do throws(Arena.Error) {
                    Benchmark.consume(try arena.allocate(count: Self.slot, alignment: .`16`))
                } catch {
                    preconditionFailure("the arena holds the slot: \(error)")
                }
            }
        }

        @Test
        func `Memory.Allocator.Arena.deallocate(_:count:alignment:) makes no allocation`() {
            var arena = Self.arena()
            let address = arena.start
            Self.record("Memory.Allocator.Arena.deallocate(_:count:alignment:)", expected: 0) {
                arena.deallocate(address, count: Self.slot, alignment: .`16`)
            }
        }
    }
#endif
