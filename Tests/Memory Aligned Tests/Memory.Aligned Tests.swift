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
#endif
