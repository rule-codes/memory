import Cardinal
import Memory
import Memory_Test_Support
import Testing

private enum Cache: Memory.Alignable {
    static var alignment: Memory.Alignment { .`16` }
}

private struct Block: Memory.Allocatable, ~Copyable {
    let heap: Memory.Heap

    var base: Memory.Address { heap.base }

    @unsafe var pointer: UnsafeMutableRawPointer { unsafe heap.pointer }

    var capacity: Memory.Address.Count { heap.capacity }
}

@Suite struct `Memory.Laws Tests` {
    @Test func `an alignable type states one alignment`() {
        #expect(Memory.Laws.alignment(of: Cache.self))
    }

    @Test(arguments: [UInt(0), 1, 64])
    func `a region starts at its pointer and keeps its capacity`(count: UInt) {
        let heap = Memory.Heap(byteCount: Memory.Address.Count(count), alignment: .`8`)
        let holds = Memory.Laws.region(heap)
        #expect(holds)
    }

    @Test(arguments: [UInt(1), 37, 4_096])
    func `a growable region holds what it was made for`(count: UInt) {
        let bytes = Memory.Address.Count(count)
        #expect(Memory.Laws.growth(Memory.Heap.self, byteCount: bytes, alignment: .`16`))
    }

    @Test func `an allocator holds what its resource held`() {
        let holds = Memory.Laws.allocator(Block(heap: Memory.Heap(byteCount: 64, alignment: .`8`)))
        #expect(holds)
    }

    @Test func `an allocation is aligned, and granted again once given back`() {
        var allocator = Memory.Allocator(Memory.Heap(byteCount: 256, alignment: .`16`))
        let holds = Memory.Laws.allocation(&allocator, count: 24, alignment: .`8`)
        #expect(holds)
    }

    @Test func `a pool keeps its laws`() {
        let violations = Memory.Pool.Laws.violations(
            makePool: {
                do throws(Memory.Pool.Error) {
                    return try Memory.Allocator<Memory.Heap>.Pool(
                        carving: Memory.Heap(byteCount: 64, alignment: .`8`),
                        slotSize: 16,
                        slotAlignment: .`8`
                    )
                } catch { preconditionFailure("64 aligned bytes hold four slots of 16") }
            },
            expectedCapacity: 4
        )
        #expect(violations.isEmpty)
    }
}
