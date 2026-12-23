#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Index
    import Memory
    import Tagged
    import Testing

    extension Allocations {
        @Test
        func `Memory.Layout.init(header:element:count:) makes no allocation`() {
            Self.record("Memory.Layout.init(header:element:count:)", expected: 0) {
                do throws(Memory.Layout.Error) {
                    let layout = try Memory.Layout(header: UInt8.self, element: UInt64.self, count: 4)
                    Benchmark.consume(layout.size)
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `Memory.Alignment.init(of:) makes no allocation`() {
            Self.record("Memory.Alignment.init(of:)", expected: 0) {
                Benchmark.consume(Memory.Alignment(of: UInt64.self))
            }
        }
    }
#endif
