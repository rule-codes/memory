import Memory
import Testing

enum `Memory.Page Tests` {}

extension `Memory.Page Tests` {
    @Suite struct `Memory page sizes expose alignment and capacities retain the unsigned range` {
        @Test func `page Size Produces Its Alignment`() throws {
            let size = Memory.Page.Size(_unchecked: Cardinal(4096 as UInt))
            let alignment = try size.alignment
            #expect(alignment == .`4096`)
            #expect(alignment.isAligned(8192))
            #expect(!alignment.isAligned(4097))
        }

        @Test func `a page size that is no power of two has no alignment`() {
            #expect(throws: Memory.Alignment.Error.notPowerOfTwo(3)) {
                _ = try Memory.Page.Size(_unchecked: Cardinal(3)).alignment
            }
        }

        @Test func `capacity Retains Unsigned Range`() {
            let capacity = Memory.Capacity(_unchecked: Cardinal(UInt.max))
            #expect(UInt64(capacity) == UInt64(UInt.max))
        }

        @Test func `a page size and a capacity convert to Int`() {
            #expect(Int(Memory.Page.Size(_unchecked: Cardinal(4096 as UInt))) == 4096)
            #expect(Int(Memory.Capacity(_unchecked: Cardinal(1 << 40 as UInt))) == 1 << 40)
        }
    }
}
