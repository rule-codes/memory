import Memory
import Testing

@Suite struct `Memory.Layout Tests` {

    private struct Narrow {
        var word: UInt32
        var tag: UInt8
    }

    @Test func `a wider element moves the first element up to its own alignment`() throws {
        let layout = try Memory.Layout(header: UInt8.self, element: UInt64.self, count: 3)
        #expect(layout.offset == 8)
        #expect(layout.size == 32)
        #expect(layout.alignment == .`8`)
    }

    @Test func `a narrower element follows the header directly and keeps the alignment of the header`() throws {
        let layout = try Memory.Layout(header: UInt64.self, element: UInt16.self, count: 3)
        #expect(layout.offset == 8)
        #expect(layout.size == 14)
        #expect(layout.alignment == .`8`)
    }

    @Test func `elements start in the tail padding of a Swift header`() throws {
        let layout = try Memory.Layout(header: Narrow.self, element: UInt8.self, count: 2)
        #expect(layout.offset == 5)
        #expect(layout.size == 7)
        #expect(layout.alignment == .`4`)
    }

    @Test func `zero elements leave the header and the padding before the first element`() throws {
        let layout = try Memory.Layout(header: UInt8.self, element: UInt64.self, count: 0)
        #expect(layout.offset == 8)
        #expect(layout.size == 8)
        #expect(layout.alignment == .`8`)
    }

    @Test func `an empty header takes no room`() throws {
        let layout = try Memory.Layout(header: Void.self, element: UInt32.self, count: 2)
        #expect(layout.offset == 0)
        #expect(layout.size == 8)
        #expect(layout.alignment == .`4`)
    }

    @Test func `a count whose bytes pass the range of Int is refused`() {
        #expect(throws: Memory.Layout.Error.overflow(count: UInt.max, stride: 8)) {
            try Memory.Layout(header: UInt8.self, element: UInt64.self, count: Index<UInt64>.Count(UInt.max))
        }
        let bytes = UInt(Int.max)
        #expect(throws: Memory.Layout.Error.overflow(count: bytes, stride: 1)) {
            try Memory.Layout(header: UInt8.self, element: UInt8.self, count: Index<UInt8>.Count(bytes))
        }
    }

    @Test func `the alignment of a type is the alignment the standard library gives it`() throws {
        #expect(Memory.Alignment(of: UInt8.self) == .byte)
        #expect(try Memory.Alignment(of: UInt64.self).magnitude(as: Int.self) == MemoryLayout<UInt64>.alignment)
        #expect(Memory.Alignment(of: Narrow.self) == .`4`)
    }

    @Test func `the largest count of bytes an Int holds has a layout`() throws {
        let bytes = UInt(Int.max)
        let layout = try Memory.Layout(header: Void.self, element: UInt8.self, count: Index<UInt8>.Count(bytes))
        #expect(layout.size == Memory.Address.Count(bytes))
    }
}
