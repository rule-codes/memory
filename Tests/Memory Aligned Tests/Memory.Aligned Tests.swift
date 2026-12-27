#if Growth
    import Index
    import Memory
    import Memory_Aligned
    import Testing

    @Suite
    struct `Memory.Aligned Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }

    extension `Memory.Aligned Tests`.Unit {
        @Test
        func `allocates with requested alignment and count`() throws {
            let alignment = try Memory.Alignment(64)
            let buffer = try Memory.Aligned(byteCount: 64, alignment: alignment)
            #expect(buffer.count == Index<Byte>.Count(64))
            let aligned = buffer.isAligned(to: alignment)
            #expect(aligned)
        }

        @Test
        func `zeroed buffer reads zero everywhere`() throws {
            let buffer = try Memory.Aligned.zeroed(byteCount: 16, alignment: try Memory.Alignment(16))
            let bytes = buffer.bytes
            for i in bytes.indices { #expect(bytes[i].bitPattern == 0) }
        }

        @Test
        func `round-trips bytes through mutable access`() throws {
            var buffer = try Memory.Aligned(byteCount: 4, alignment: try Memory.Alignment(8))
            do {
                var bytes = buffer.mutableSpan
                for i in 0..<4 { bytes[i] = Byte(bitPattern: UInt8(i + 1)) }
            }
            #expect(buffer.bytes[3].bitPattern == 4)
        }
    }

    extension `Memory.Aligned Tests`.Unit {
        @Test
        func `an optional aligned buffer takes no more room than the buffer`() {
            #expect(MemoryLayout<Memory.Aligned?>.stride == MemoryLayout<Memory.Aligned>.stride)
        }
    }

    extension `Memory.Aligned Tests`.`Edge Case` {
        @Test
        func `a buffer of no bytes keeps its alignment and grows`() throws {
            var buffer = try Memory.Aligned(byteCount: 0, alignment: .`4096`)
            #expect(buffer.count == .zero)
            let isAligned = buffer.isAligned(to: .`4096`)
            #expect(isAligned)
            let isEmpty = buffer.bytes.isEmpty
            #expect(isEmpty)
            try buffer.reserve(minimum: 3)
            #expect(buffer.count >= 3)
        }

        @Test(arguments: [UInt(Int.max) + 1, UInt.max])
        func `more bytes than an Int counts are refused`(_ count: UInt) {
            do throws(Memory.Aligned.Error) {
                _ = try Memory.Aligned.zeroed(byteCount: Index<Byte>.Count(count), alignment: .byte)
                Issue.record("an unrepresentable count was allocated")
            } catch {
                #expect(error == .allocationFailed)
            }
        }
    }

    extension `Memory.Aligned Tests`.Integration {
        @Test
        func `the span shows what was written through the mutable span`() throws {
            var buffer = try Memory.Aligned.zeroed(byteCount: 4, alignment: try Memory.Alignment(8))
            do {
                var bytes = buffer.mutableSpan
                bytes[2] = Byte(bitPattern: 9)
            }
            let span = buffer.span
            #expect(span.count == 4)
            #expect(span[1].bitPattern == 0 && span[2].bitPattern == 9)
        }
    }
#endif
