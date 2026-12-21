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
        func `Memory.Aligned.reserve(__unchecked:minimum:) makes one allocation past that of the region it grows`() {
            Self.record("Memory.Aligned.reserve(__unchecked:minimum:)", expected: 2) {
                var aligned = Self.aligned()
                aligned.reserve(__unchecked: (), minimum: Self.large)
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

        @Test
        func `Memory.Aligned.withSpan(_:) makes no allocation`() {
            let aligned = Self.aligned()
            Self.record("Memory.Aligned.withSpan(_:)", expected: 0) {
                Benchmark.consume(aligned.withSpan { span in span.byteCount })
            }
        }

        @Test
        func `Memory.Aligned.withMutableSpan(_:) makes no allocation`() {
            var aligned = Self.aligned()
            Self.record("Memory.Aligned.withMutableSpan(_:)", expected: 0) {
                Benchmark.consume(aligned.withMutableSpan { span in span.byteCount })
            }
        }

        @Test
        func `Memory.Aligned subscript by index makes no allocation`() {
            let aligned = Self.aligned()
            Self.record("Memory.Aligned.subscript(_: Index<Byte>)", expected: 0) {
                Benchmark.consume(aligned[.zero])
            }
        }

        @Test
        func `Memory.Aligned.copy(from:at:) makes no allocation`() {
            var aligned = Self.aligned()
            let source = Self.aligned()
            Self.record("Memory.Aligned.copy(from:at:)", expected: 0) {
                aligned.copy(from: source.bytes)
            }
        }

        @Test
        func `Memory.Aligned.zero() makes no allocation`() {
            var aligned = Self.aligned()
            Self.record("Memory.Aligned.zero()", expected: 0) {
                aligned.zero()
            }
        }

        @Test
        func `Memory.Aligned.zero(range:) makes no allocation`() {
            var aligned = Self.aligned()
            Self.record("Memory.Aligned.zero(range:)", expected: 0) {
                aligned.zero(range: 0..<8)
            }
        }

        @Test
        func `Memory.Aligned.zero(from:) makes no allocation`() {
            var aligned = Self.aligned()
            Self.record("Memory.Aligned.zero(from:)", expected: 0) {
                aligned.zero(from: .zero)
            }
        }

        @Test
        func `Memory.Aligned subscript by range makes no allocation`() {
            let aligned = Self.aligned()
            Self.record("Memory.Aligned.subscript(_: Swift.Range<Int>)", expected: 0) {
                Benchmark.consume(aligned[0..<8].count)
            }
        }

        @Test
        func `Memory.Aligned subscript by range from makes no allocation`() {
            let aligned = Self.aligned()
            Self.record("Memory.Aligned.subscript(_: PartialRangeFrom<Int>)", expected: 0) {
                Benchmark.consume(aligned[8...].count)
            }
        }

        @Test
        func `Memory.Aligned subscript by range up to makes no allocation`() {
            let aligned = Self.aligned()
            Self.record("Memory.Aligned.subscript(_: PartialRangeUpTo<Int>)", expected: 0) {
                Benchmark.consume(aligned[..<8].count)
            }
        }

        @Test
        func `Memory.Aligned subscript by range through makes no allocation`() {
            let aligned = Self.aligned()
            Self.record("Memory.Aligned.subscript(_: PartialRangeThrough<Int>)", expected: 0) {
                Benchmark.consume(aligned[...7].count)
            }
        }
    }
#endif
