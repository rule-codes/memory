import Memory
import Standard_Library_Extensions_Test_Support
import Tagged
import Testing

enum `Memory.Pool Tests` {}

extension `Memory.Pool Tests` {
    @Suite struct Test {}
}

extension `Memory.Pool Tests`.Test {

    static func pool() throws(Memory.Pool.Error) -> Memory.Allocator<Memory.Heap>.Pool {
        try Memory.Allocator<Memory.Heap>.Pool(
            carving: Memory.Heap(byteCount: Memory.Address.Count(UInt(256)), alignment: .`16`),
            slotSize: Memory.Address.Count(UInt(24)),
            slotAlignment: .`8`
        )
    }
}

extension `Memory.Pool Tests`.Test {

    @Test func `a request smaller than the slot is served`() throws {
        var pool = try `Memory.Pool Tests`.Test.pool()
        let address = try pool.allocate(count: Memory.Address.Count(UInt(16)), alignment: .`8`)
        #expect(pool.allocated == .one)
        #expect(Memory.Alignment.`8`.isAligned(address.bitPattern))
    }

    @Test func `a request of exactly the slot size is served`() throws {
        var pool = try `Memory.Pool Tests`.Test.pool()
        _ = try pool.allocate(count: Memory.Address.Count(UInt(24)), alignment: .`8`)
        #expect(pool.allocated == .one)
    }

    @Test func `a smaller alignment than the slot alignment is served`() throws {
        var pool = try `Memory.Pool Tests`.Test.pool()
        let address = try pool.allocate(count: Memory.Address.Count(UInt(8)), alignment: .`4`)
        #expect(pool.allocated == .one)
        #expect(Memory.Alignment.`4`.isAligned(address.bitPattern))
    }

    @Test func `served requests stay distinct and return to the pool`() throws {
        var pool = try `Memory.Pool Tests`.Test.pool()
        let first = try pool.allocate(count: Memory.Address.Count(UInt(24)), alignment: .`8`)
        let second = try pool.allocate(count: Memory.Address.Count(UInt(1)), alignment: .`1`)
        #expect(first != second)
        pool.deallocate(first, count: Memory.Address.Count(UInt(24)), alignment: .`8`)
        pool.deallocate(second, count: Memory.Address.Count(UInt(1)), alignment: .`1`)
        #expect(pool.allocated == .zero)
    }
}

extension `Memory.Pool Tests`.Test {

    @Test func `a request larger than the slot is rejected without consuming a slot`() throws {
        var pool = try `Memory.Pool Tests`.Test.pool()
        let available = pool.available
        let expected = Memory.Pool.Error.requestExceedsSlot(
            requested: Memory.Address.Count(UInt(25)),
            slot: Memory.Address.Count(UInt(24))
        )
        #expect(throws: expected) {
            _ = try pool.allocate(count: Memory.Address.Count(UInt(25)), alignment: .`8`)
        }
        #expect(pool.allocated == .zero)
        #expect(pool.available == available)
    }

    @Test func `a larger alignment than the slot alignment is rejected without consuming a slot`() throws {
        var pool = try `Memory.Pool Tests`.Test.pool()
        let available = pool.available
        let expected = Memory.Pool.Error.alignmentExceedsSlot(requested: .`16`, slot: .`8`)
        #expect(throws: expected) {
            _ = try pool.allocate(count: Memory.Address.Count(UInt(8)), alignment: .`16`)
        }
        #expect(pool.allocated == .zero)
        #expect(pool.available == available)
    }

    @Test func `a rejected request leaves the pool able to serve a valid one`() throws {
        var pool = try `Memory.Pool Tests`.Test.pool()
        let expected = Memory.Pool.Error.requestExceedsSlot(
            requested: Memory.Address.Count(UInt(64)),
            slot: Memory.Address.Count(UInt(24))
        )
        #expect(throws: expected) {
            _ = try pool.allocate(count: Memory.Address.Count(UInt(64)), alignment: .`8`)
        }
        _ = try pool.allocate(count: Memory.Address.Count(UInt(24)), alignment: .`8`)
        #expect(pool.allocated == .one)
    }
}

extension `Memory.Pool Tests`.Test {

    @safe
    struct Offset: Memory.Region, ~Copyable {
        let allocation: UnsafeMutableRawPointer

        init() {
            unsafe self.allocation = UnsafeMutableRawPointer.allocate(byteCount: 256, alignment: 16)
        }

        var pointer: UnsafeMutableRawPointer { unsafe allocation.advanced(by: 4) }
        var base: Memory.Address { unsafe Memory.Address(pointer) }
        var capacity: Memory.Address.Count { Memory.Address.Count(UInt(252)) }

        deinit { unsafe allocation.deallocate() }
    }

    @Test func `a backing whose base is not aligned to the slot alignment is rejected`() {
        #expect(throws: Memory.Pool.Error.backingMisaligned(required: .`8`)) {
            _ = try Memory.Allocator<Offset>.Pool(
                carving: Offset(),
                slotSize: Memory.Address.Count(UInt(24)),
                slotAlignment: .`8`
            )
        }
    }

    @Test func `a backing aligned to the slot alignment carves aligned slots`() throws {
        var pool = try Memory.Allocator<Offset>.Pool(
            carving: Offset(),
            slotSize: Memory.Address.Count(UInt(24)),
            slotAlignment: .`4`
        )
        let address = try pool.allocate(count: Memory.Address.Count(UInt(24)), alignment: .`4`)
        #expect(Memory.Alignment.`4`.isAligned(address.bitPattern))
    }
}

extension `Memory.Pool Tests`.Test {

    @Test func `a reset pool serves every slot again`() throws {
        var pool = try `Memory.Pool Tests`.Test.pool()
        var first: [UInt] = []
        while !pool.isExhausted { first.append(Int(bitPattern: try pool.allocate()).magnitude) }
        #expect(pool.available == .zero)
        #expect(throws: Memory.Pool.Error.exhausted(capacity: pool.capacity)) { _ = try pool.allocate() }

        pool.reset()
        #expect(pool.allocated == .zero)
        #expect(pool.available == pool.capacity)
        var second: [UInt] = []
        while !pool.isExhausted { second.append(Int(bitPattern: try pool.allocate()).magnitude) }
        #expect(second == first)
    }
}

extension `Memory.Pool Tests`.Test {
    struct Fixed: Memory.Region {
        var base: Memory.Address
        var capacity: Memory.Address.Count
        var pointer: UnsafeMutableRawPointer { unsafe UnsafeMutableRawPointer(unchecked: base) }
    }

    static func refusal(base: UInt = 4096, capacity: UInt, slot: UInt, alignment: Memory.Alignment = .`8`) -> Memory.Pool.Error? {
        do throws(Memory.Pool.Error) {
            _ = try Memory.Allocator<Fixed>.Pool(
                carving: Fixed(base: Memory.Address(_unchecked: Ordinal(base)), capacity: Memory.Address.Count(capacity)),
                slotSize: Memory.Address.Count(slot),
                slotAlignment: alignment
            )
            return nil
        } catch {
            return error
        }
    }

    @Test func `a slot holds at least the index of the next free slot`() {
        let size = UInt(MemoryLayout<Index<Memory.Pool.Slot>>.size)
        #expect(Self.refusal(capacity: 64, slot: size) == nil)
        #expect(
            Self.refusal(capacity: 64, slot: size - 1)
                == .slotSizeTooSmall(requested: Memory.Address.Count(size - 1), minimum: Memory.Address.Count(size))
        )
    }

    @Test func `a backing without room for one slot carves no pool`() {
        #expect(Self.refusal(capacity: 24, slot: 24) == nil)
        #expect(Self.refusal(capacity: 23, slot: 24) == .invalidCapacity)
        #expect(Self.refusal(capacity: 64, slot: UInt.max) == .invalidCapacity)
        #expect(Self.refusal(capacity: 64, slot: UInt(Int.max) + 1) == .invalidCapacity)
        #expect(Self.refusal(base: 0, capacity: 64, slot: 8) == .invalidCapacity)
        #expect(Self.refusal(base: UInt.max - 7, capacity: 16, slot: 8) == .invalidCapacity)
    }

    @Test func `the last slot of the largest backing has its address inside that backing`() throws {
        let pool = try Memory.Allocator<Fixed>.Pool(
            carving: Fixed(base: Memory.Address(_unchecked: Ordinal(4096)), capacity: Memory.Address.Count(UInt(Int.max))),
            slotSize: Memory.Address.Count(UInt(1) << 60),
            slotAlignment: .`8`
        )
        #expect(pool.capacity == 7)
        let last = unsafe pool.pointer(at: Index<Memory.Pool.Slot>(_unchecked: Ordinal(6)))
        #expect(UInt(bitPattern: last) == 4096 + 6 << 60)
    }

    @Test(.hang) func `the slot past the last one has no pointer`() async throws {
        await #expect(processExitsWith: .failure) {
            let pool = try `Memory.Pool Tests`.Test.pool()
            _ = unsafe pool.pointer(at: pool.capacity.map(Ordinal.init))
        }
    }
}

extension `Memory.Pool Tests`.Test {
    @Test func `the pool finds the slot of its own pointers and of no other`() throws {
        var pool = try `Memory.Pool Tests`.Test.pool()
        let first = try pool.allocate()
        let start = unsafe pool.pointer(at: first)
        #expect(unsafe pool.index(for: start) == first)
        #expect(unsafe pool.index(for: start - 1) == nil)
        #expect(unsafe pool.index(for: start + 1) == nil)
        let last = Index<Memory.Pool.Slot>(_unchecked: Ordinal(pool.capacity.underlying.rawValue - 1))
        #expect(unsafe pool.index(for: pool.pointer(at: last)) == last)
        #expect(unsafe pool.index(for: pool.pointer(at: last) + 24) == nil)
        do throws(Memory.Pool.Error) {
            unsafe try pool.deallocate(start + 1)
            Issue.record("a pointer inside a slot was taken back")
        } catch {
            #expect(error == .foreignPointer)
        }
    }

    @Test func `freed slots are served again, the last one first`() throws {
        var pool = try `Memory.Pool Tests`.Test.pool()
        let (first, second) = (try pool.allocate(), try pool.allocate())
        try pool.deallocate(at: first)
        try pool.deallocate(at: second)
        #expect(pool.allocated == .zero)
        #expect(try pool.allocate() == second)
        #expect(try pool.allocate() == first)
        #expect(pool.allocated == 2)
        try pool.deallocate(at: first)
        #expect(pool.allocated == .one)
    }

    @Test func `slots aligned to less than an index are freed and served again`() throws {
        var pool = try Memory.Allocator<Offset>.Pool(carving: Offset(), slotSize: 12, slotAlignment: .`4`)
        let (first, second) = (try pool.allocate(), try pool.allocate())
        try pool.deallocate(at: second)
        try pool.deallocate(at: first)
        #expect(try pool.allocate() == first)
        #expect(try pool.allocate() == second)
    }

    @Test func `a slot that is not out is not taken back`() throws {
        var pool = try `Memory.Pool Tests`.Test.pool()
        let slot = try pool.allocate()
        pool.reset()
        let beyond = [64, 128, UInt.max].map { Index<Memory.Pool.Slot>(_unchecked: Ordinal($0)) }
        for index in [slot, pool.capacity.map(Ordinal.init)] + beyond {
            #expect(throws: Memory.Pool.Error.doubleFree) { try pool.deallocate(at: index) }
        }
        #expect(pool.allocated == .zero)
    }

    @Test func `an address outside the pool changes nothing when it is given back`() throws {
        var pool = try `Memory.Pool Tests`.Test.pool()
        let address = try pool.allocate(count: 24, alignment: .`8`)
        pool.deallocate(Memory.Address(_unchecked: Ordinal(0)), count: 24, alignment: .`8`)
        pool.deallocate(Memory.Address(_unchecked: Ordinal(address.bitPattern + 1)), count: 24, alignment: .`8`)
        #expect(pool.allocated == .one)
    }

    @Test func `a freed slot that was written over is not followed out of the pool`() throws {
        var pool = try `Memory.Pool Tests`.Test.pool()
        let slot = try pool.allocate()
        try pool.deallocate(at: slot)
        unsafe pool.pointer(at: slot).storeBytes(of: UInt.max, as: UInt.self)
        #expect(try pool.allocate() == slot)
        #expect(throws: Memory.Pool.Error.foreignPointer) { _ = try pool.allocate() }
        #expect(pool.allocated == .one)
    }
}
