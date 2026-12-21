#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Memory
    import Testing

    extension Allocations {
        static let region = Memory.Map.Region(base: Self.address, length: Self.count)

        static func map() -> Memory.Map {
            Memory.Map(
                region: Self.region,
                offset: .zero,
                length: Self.count,
                access: .read,
                sharing: .private,
                safety: .unchecked,
                lockToken: nil,
                unmap: { _ in }
            )
        }

        @Test
        func `Memory.Map.init makes no allocation`() {
            Self.record("Memory.Map.init(region:offset:length:access:sharing:safety:lockToken:unmap:)", expected: 0) {
                let map = Self.map()
                Benchmark.consume(map)
            }
        }

        @Test
        func `Memory.Map.region makes no allocation`() {
            let map = Self.map()
            Self.record("Memory.Map.region", expected: 0) {
                Benchmark.consume(map.region)
            }
        }

        @Test
        func `Memory.Map.offset makes no allocation`() {
            let map = Self.map()
            Self.record("Memory.Map.offset", expected: 0) {
                Benchmark.consume(map.offset)
            }
        }

        @Test
        func `Memory.Map.length makes no allocation`() {
            let map = Self.map()
            Self.record("Memory.Map.length", expected: 0) {
                Benchmark.consume(map.length)
            }
        }

        @Test
        func `Memory.Map.span makes no allocation`() {
            let map = Self.map()
            Self.record("Memory.Map.span", expected: 0) {
                Benchmark.consume(map.span.count)
            }
        }

        @Test
        func `Memory.Map.Region.init(base:length:) makes no allocation`() {
            let address = Self.address
            Self.record("Memory.Map.Region.init(base:length:)", expected: 0) {
                Benchmark.consume(Memory.Map.Region(base: address, length: Self.count))
            }
        }

        @Test
        func `Memory.Map.Region.count makes no allocation`() {
            let region = Self.region
            Self.record("Memory.Map.Region.count", expected: 0) {
                Benchmark.consume(region.count)
            }
        }

        @Test
        func `Memory.Map.Access.Allows.read makes no allocation`() {
            let allows = Memory.Map.Access.read.allows
            Self.record("Memory.Map.Access.Allows.read", expected: 0) {
                Benchmark.consume(allows.read)
            }
        }

        @Test
        func `Memory.Map.Access.Allows.write makes no allocation`() {
            let allows = Memory.Map.Access.read.allows
            Self.record("Memory.Map.Access.Allows.write", expected: 0) {
                Benchmark.consume(allows.write)
            }
        }
    }
#endif
