#if TaggedMemory
    import Cardinal
    import Memory
    import Ordinal
    import Tagged
    import Testing

    enum `Memory Tagged Tests` {}

    extension `Memory Tagged Tests` {
        @Suite
        struct `Memory × Tagged` {

            static func count(_ value: UInt) -> Memory.Address.Count {
                Memory.Address.Count(_unchecked: Cardinal(value))
            }

            @Test
            func `raw allocation accepts tagged Memory count`() throws {
                let byteCount = Self.count(UInt(MemoryLayout<UInt64>.size))
                let pointer = unsafe try #require(UnsafeMutableRawPointer.allocate(count: byteCount, alignment: .`8`))
                defer { unsafe pointer.deallocate() }

                unsafe pointer.storeBytes(of: UInt64(0xCAFE_BABE), as: UInt64.self)
                let value = unsafe pointer.load(as: UInt64.self)
                #expect(value == 0xCAFE_BABE)
            }

            @Test
            func `memory property initializes a native Cardinal count`() {
                let byteCount = MemoryLayout<Int>.stride * 3
                let pointer = UnsafeMutableRawPointer.allocate(
                    byteCount: byteCount,
                    alignment: MemoryLayout<Int>.alignment
                )
                defer { unsafe pointer.deallocate() }

                let initialized = unsafe pointer.memory.initialize(
                    as: Int.self,
                    repeating: 7,
                    count: Cardinal(3)
                )
                defer { unsafe initialized.deinitialize(count: 3) }

                #expect(unsafe initialized[0] == 7)
                #expect(unsafe initialized[2] == 7)
            }

            @Test
            func `memory property copies the bytes of a span`() throws {
                let source: [UInt32] = [11, 22]
                let byteCount = Self.count(UInt(MemoryLayout<UInt32>.stride * source.count))
                let destination = unsafe try #require(UnsafeMutableRawPointer.allocate(count: byteCount, alignment: .`4`))
                defer { unsafe destination.deallocate() }

                unsafe destination.memory.copy(from: source.span.bytes)

                let typed = unsafe destination.assumingMemoryBound(to: UInt32.self)
                #expect(unsafe typed[0] == 11)
                #expect(unsafe typed[1] == 22)
            }

            @Test
            func `no pointer is given for a request that no memory can hold`() throws {
                #expect(unsafe UnsafeMutableRawPointer.allocate(count: Self.count(UInt.max), alignment: .`8`) == nil)
                let half = try Memory.Alignment(Cardinal(UInt(1) << (UInt.bitWidth - 1)))
                #expect(unsafe UnsafeMutableRawPointer.allocate(count: Self.count(1), alignment: half) == nil)
            }

            @Test
            func `copying an empty span writes nothing`() {
                let destination = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
                defer { unsafe destination.deallocate() }
                unsafe destination.storeBytes(of: 7, as: UInt8.self)
                unsafe destination.memory.copy(from: RawSpan())
                #expect(unsafe destination.load(as: UInt8.self) == 7)
            }
        }
    }
#endif
