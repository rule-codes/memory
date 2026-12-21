#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Memory
    import Sequence
    import Span
    import Testing

    extension Allocations {
        @Test
        func `Memory.Cursor.next() makes no allocation`() {
            var cursor = Memory.Cursor(Integers())
            Self.record("Memory.Cursor.next()", expected: 0) {
                Benchmark.consume(cursor.next())
            }
        }

        @Test
        func `Span.Protocol.makeIterator() makes no allocation`() {
            Self.record("Span.`Protocol`.makeIterator()", expected: 0) {
                Benchmark.consume(Integers().makeIterator())
            }
        }

        @Test
        func `Span.Protocol.snapshot() makes one allocation for the array it copies to`() {
            Self.record("Span.`Protocol`.snapshot()", expected: 1) {
                Benchmark.consume(Integers().snapshot())
            }
        }

        @Test
        func `Memory.Lock.Token.release() makes no allocation`() {
            Self.record("Memory.Lock.Token.release()", expected: 0) {
                var token = Memory.Lock.Token {}
                token.release()
                Benchmark.consume(token)
            }
        }
    }
#endif
