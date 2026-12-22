#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Growth
    import Index
    import Memory
    import Memory_Aligned
    import Testing

    extension Allocations {
        static let small = Index<Byte>.Count(64)

        static let large = Index<Byte>.Count(256)

        static func aligned() -> Memory.Aligned {
            do throws(Memory.Aligned.Error) {
                return try Memory.Aligned(byteCount: Self.small, alignment: .`16`)
            } catch {
                preconditionFailure("a region of 64 bytes is made: \(error)")
            }
        }

        @Test
        func `Growth.Policy.paged(_:) makes one allocation for the context of its closure`() {
            Self.record("Growth.Policy.paged(_:)", expected: 1) {
                Benchmark.consume(Growth.Policy<Int>.paged(.`16`))
            }
        }

        @Test
        func `Memory.Aligned.init(byteCount:alignment:growth:) makes its one allocation`() {
            Self.record("Memory.Aligned.init(byteCount:alignment:growth:)", expected: 1) {
                do throws(Memory.Aligned.Error) {
                    Benchmark.consume(try Memory.Aligned(byteCount: Self.small, alignment: .`16`))
                } catch {
                    preconditionFailure("the region is made: \(error)")
                }
            }
        }

        @Test
        func `Memory.Aligned.zeroed(byteCount:alignment:growth:) makes its one allocation`() {
            Self.record("Memory.Aligned.zeroed(byteCount:alignment:growth:)", expected: 1) {
                do throws(Memory.Aligned.Error) {
                    Benchmark.consume(try Memory.Aligned.zeroed(byteCount: Self.small, alignment: .`16`))
                } catch {
                    preconditionFailure("the region is made: \(error)")
                }
            }
        }

        @Test
        func `Memory.Aligned.reserve(minimum:) makes one allocation past that of the region it grows`() {
            Self.record("Memory.Aligned.reserve(minimum:)", expected: 2) {
                var aligned = Self.aligned()
                do throws(Memory.Aligned.Error) {
                    Benchmark.consume(try aligned.reserve(minimum: Self.large))
                } catch {
                    preconditionFailure("the region is made: \(error)")
                }
                Benchmark.consume(aligned)
            }
        }

        @Test
        func `Memory.Aligned.replace(minimum:) makes one allocation past that of the region it replaces`() {
            Self.record("Memory.Aligned.replace(minimum:)", expected: 2) {
                var aligned = Self.aligned()
                do throws(Memory.Aligned.Error) {
                    Benchmark.consume(try aligned.replace(minimum: Self.large))
                } catch {
                    preconditionFailure("the region is made: \(error)")
                }
                Benchmark.consume(aligned)
            }
        }

        @Test
        func `Memory.Aligned.isAligned(to:) makes no allocation`() {
            let aligned = Self.aligned()
            Self.record("Memory.Aligned.isAligned(to:)", expected: 0) {
                Benchmark.consume(aligned.isAligned(to: .`16`))
            }
        }

        @Test
        func `Memory.Aligned.bytes makes no allocation`() {
            let aligned = Self.aligned()
            Self.record("Memory.Aligned.bytes", expected: 0) {
                Benchmark.consume(aligned.bytes.count)
            }
        }

        @Test
        func `Memory.Aligned.span makes no allocation`() {
            let aligned = Self.aligned()
            Self.record("Memory.Aligned.span", expected: 0) {
                Benchmark.consume(aligned.span.count)
            }
        }

        @Test
        func `Memory.Aligned.mutableSpan makes no allocation`() {
            var aligned = Self.aligned()
            Self.record("Memory.Aligned.mutableSpan", expected: 0) {
                Benchmark.consume(aligned.mutableSpan.count)
            }
        }
    }
#endif
