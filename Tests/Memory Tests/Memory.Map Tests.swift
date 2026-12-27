#if Map
    import Byte
    import Testing

    @testable import Memory

    extension Memory.Map {
        @Suite struct Test {
            @Test func `namespace is available`() {

                #expect(Bool(true))
            }
        }
    }

    extension Memory.Map.Test {
        @Test func `a mapping shows its length of bytes from its offset on`() {
            let buffer = UnsafeMutableRawBufferPointer.allocate(byteCount: 8, alignment: 1)
            for index in 0..<8 { unsafe buffer[index] = UInt8(index) }
            let map = Memory.Map(
                region: Memory.Map.Region(base: unsafe Memory.Address(buffer.baseAddress!), length: 8),
                offset: 2,
                length: 4,
                access: .read,
                sharing: .private,
                safety: .unchecked,
                lockToken: nil,
                unmap: { _ in unsafe buffer.deallocate() }
            )
            #expect(map.offset == 2)
            #expect(map.length == 4)
            let span = map.span
            var bytes: [UInt8] = []
            for index in span.indices { bytes.append(span[index].bitPattern) }
            #expect(bytes == [2, 3, 4, 5])
        }

        @Test(arguments: [nil, Memory.Address(_unchecked: Ordinal(0))])
        func `a mapping without memory shows no bytes`(base: Memory.Address?) {
            let map = Memory.Map(
                region: base.map { Memory.Map.Region(base: $0, length: 8) },
                offset: 0,
                length: 8,
                access: .read,
                sharing: .private,
                safety: .unchecked,
                lockToken: nil,
                unmap: { _ in }
            )
            let isEmpty = map.span.isEmpty
            #expect(isEmpty)
        }

        @Test func `an access allows what it holds and nothing else`() {
            let (read, write): (Memory.Map.Access, Memory.Map.Access) = (.read, .write)
            #expect(read.allows.read && !read.allows.write)
            #expect(!write.allows.read && write.allows.write)
            let both = read.union(write)
            #expect(both.allows.read && both.allows.write)
        }

        @Test func `flags combine bit by bit`() {
            #expect(Memory.Map.Options(rawValue: 1) | Memory.Map.Options(rawValue: 4) == Memory.Map.Options(rawValue: 5))
            #expect(Memory.Map.Sync.Options(rawValue: 1) | Memory.Map.Sync.Options(rawValue: 4) == Memory.Map.Sync.Options(rawValue: 5))
            #expect(Memory.Map.Advice(rawValue: 3).rawValue == 3)
        }

        @Test func `a protection holds the protections it is made of`() {
            let (read, write) = (Memory.Map.Protection(rawValue: 1), Memory.Map.Protection(rawValue: 2))
            let both: Memory.Map.Protection = [read, write]
            #expect(both.contains(read) && both.contains(write))
            #expect(!read.contains(both))
            #expect(([] as Memory.Map.Protection) == .none)
        }

        @Test func `the default safety shares a read and excludes on a write`() {
            #expect(Memory.Map.Safety.default.read == .coordinated(.shared, scope: .mapped))
            #expect(Memory.Map.Safety.default.write == .coordinated(.exclusive, scope: .mapped))
        }

        @Test func `an error names the call that failed and why`() {
            #expect(Memory.Map.Error.map(.posix(12)).description == "mmap failed (posix(12))")
            #expect(Memory.Map.Error.unmap(.posix(22)).description == "munmap failed (posix(22))")
            #expect(Memory.Map.Error.sync(.posix(5)).description == "msync failed (posix(5))")
            #expect(Memory.Map.Error.protect(.posix(13)).description == "mprotect failed (posix(13))")
            #expect(Memory.Map.Error.exhausted.description == "out of memory")
            #expect(Memory.Map.Error.invalid(.length).description == "invalid argument: length must be greater than zero")
            #expect(Memory.Map.Error.invalid(.alignment).description == "invalid argument: address alignment is invalid")
            #expect(Memory.Map.Error.invalid(.offset).description == "invalid argument: offset is invalid")
        }
    }
#endif
