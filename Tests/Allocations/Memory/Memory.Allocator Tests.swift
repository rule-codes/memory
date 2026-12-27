#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Index
    import Memory
    import Tagged
    import Testing

    extension Allocations {
        typealias Pool = Memory.Allocator<Memory.Foreign>.Pool

        static let slot = Memory.Address.Count(UInt(16))

        static func pool() -> Pool {
            do throws(Pool.Error) {
                return try Pool(carving: Self.foreign(), slotSize: Self.slot, slotAlignment: .`16`)
            } catch {
                preconditionFailure("the buffer holds sixteen slots: \(error)")
            }
        }

        @Test
        func `Memory.Allocatable.allocator() makes no allocation`() {
            Self.record("__MemoryAllocatableProtocol.allocator()", expected: 0) {
                Benchmark.consume(Fixed().allocator())
            }
        }

        @Test
        func `Memory.Allocator.init(_:) makes no allocation`() {
            Self.record("Memory.Allocator.init(_:)", expected: 0) {
                Benchmark.consume(Memory.Allocator(Self.foreign()))
            }
        }

        @Test
        func `Memory.Allocator.base makes no allocation`() {
            let allocator = Memory.Allocator(Self.foreign())
            Self.record("Memory.Allocator.base", expected: 0) {
                Benchmark.consume(allocator.base)
            }
        }

        @Test
        func `Memory.Allocator.capacity makes no allocation`() {
            let allocator = Memory.Allocator(Self.foreign())
            Self.record("Memory.Allocator.capacity", expected: 0) {
                Benchmark.consume(allocator.capacity)
            }
        }

        @Test
        func `Memory.Allocator.allocate(count:alignment:) makes no allocation`() {
            var allocator = Memory.Allocator(Self.foreign())
            Self.record("Memory.Allocator.allocate(count:alignment:)", expected: 0) {
                do throws(Memory.Allocator<Memory.Foreign>.Error) {
                    Benchmark.consume(try allocator.allocate(count: Self.slot, alignment: .`16`))
                } catch {
                    preconditionFailure("the region holds the slot: \(error)")
                }
            }
        }

        @Test
        func `Memory.Allocator.deallocate(_:count:alignment:) makes no allocation`() {
            var allocator = Memory.Allocator(Self.foreign())
            Self.record("Memory.Allocator.deallocate(_:count:alignment:)", expected: 0) {
                allocator.deallocate(Self.address, count: Self.slot, alignment: .`16`)
            }
        }

        @Test
        func `Memory.Allocator.Pool.init(carving:slotSize:slotAlignment:) makes one allocation for its bitmap`() {
            Self.record("Memory.Allocator.Pool.init(carving:slotSize:slotAlignment:)", expected: 1) {
                Benchmark.consume(Self.pool())
            }
        }

        @Test
        func `Memory.Allocator.Pool.capacity makes no allocation`() {
            let pool = Self.pool()
            Self.record("Memory.Allocator.Pool.capacity", expected: 0) {
                Benchmark.consume(pool.capacity)
            }
        }

        @Test
        func `Memory.Allocator.Pool.allocated makes no allocation`() {
            let pool = Self.pool()
            Self.record("Memory.Allocator.Pool.allocated", expected: 0) {
                Benchmark.consume(pool.allocated)
            }
        }

        @Test
        func `Memory.Allocator.Pool.available makes no allocation`() {
            let pool = Self.pool()
            Self.record("Memory.Allocator.Pool.available", expected: 0) {
                Benchmark.consume(pool.available)
            }
        }

        @Test
        func `Memory.Allocator.Pool.isExhausted makes no allocation`() {
            let pool = Self.pool()
            Self.record("Memory.Allocator.Pool.isExhausted", expected: 0) {
                Benchmark.consume(pool.isExhausted)
            }
        }

        @Test
        func `Memory.Allocator.Pool.allocate() makes no allocation`() {
            var pool = Self.pool()
            Self.record("Memory.Allocator.Pool.allocate()", expected: 0) {
                pool.reset()
                do throws(Pool.Error) {
                    Benchmark.consume(try pool.allocate())
                } catch {
                    preconditionFailure("the pool holds a free slot: \(error)")
                }
            }
        }

        @Test
        func `Memory.Allocator.Pool.deallocate(at:) makes no allocation`() {
            var pool = Self.pool()
            Self.record("Memory.Allocator.Pool.deallocate(at:)", expected: 0) {
                do throws(Pool.Error) {
                    let slot = try pool.allocate()
                    Benchmark.consume(try pool.deallocate(at: slot))
                } catch {
                    preconditionFailure("the pool holds a free slot: \(error)")
                }
            }
        }

        @Test
        func `Memory.Allocator.Pool.deallocate(_:) makes no allocation`() {
            var pool = Self.pool()
            Self.record("Memory.Allocator.Pool.deallocate(_:)", expected: 0) {
                do throws(Pool.Error) {
                    let slot = try pool.allocate()
                    let pointer = unsafe pool.pointer(at: slot)
                    Benchmark.consume(unsafe try pool.deallocate(pointer))
                } catch {
                    preconditionFailure("the pool holds a free slot: \(error)")
                }
            }
        }

        @Test
        func `Memory.Allocator.Pool.reset() makes no allocation`() {
            var pool = Self.pool()
            Self.record("Memory.Allocator.Pool.reset()", expected: 0) {
                pool.reset()
            }
        }

        @Test
        func `Memory.Allocator.Pool.pointer(at:) makes no allocation`() {
            let pool = Self.pool()
            Self.record("Memory.Allocator.Pool.pointer(at:)", expected: 0) {
                Benchmark.consume(unsafe pool.pointer(at: .zero))
            }
        }

        @Test
        func `Memory.Allocator.Pool.index(for:) makes no allocation`() {
            let pool = Self.pool()
            let start = unsafe Self.start
            Self.record("Memory.Allocator.Pool.index(for:)", expected: 0) {
                Benchmark.consume(unsafe pool.index(for: start))
            }
        }

        @Test
        func `Memory.Allocator.Pool.allocate(count:alignment:) makes no allocation`() {
            var pool = Self.pool()
            Self.record("Memory.Allocator.Pool.allocate(count:alignment:)", expected: 0) {
                pool.reset()
                do throws(Pool.Error) {
                    Benchmark.consume(try pool.allocate(count: Self.slot, alignment: .`16`))
                } catch {
                    preconditionFailure("the pool holds a free slot: \(error)")
                }
            }
        }

        @Test
        func `Memory.Allocator.Pool.deallocate(_:count:alignment:) makes no allocation`() {
            var pool = Self.pool()
            Self.record("Memory.Allocator.Pool.deallocate(_:count:alignment:)", expected: 0) {
                do throws(Pool.Error) {
                    let address = try pool.allocate(count: Self.slot, alignment: .`16`)
                    pool.deallocate(address, count: Self.slot, alignment: .`16`)
                } catch {
                    preconditionFailure("the pool holds a free slot: \(error)")
                }
            }
        }
    }
#endif
