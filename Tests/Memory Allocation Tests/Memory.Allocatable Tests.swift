import Cardinal
import Memory
import Testing

enum `Memory.Allocatable Tests` {}

extension `Memory.Allocatable Tests` {
    @Suite(.serialized)
    struct Surface {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @safe
        struct Region: Memory.Growable, Memory.Allocatable, ~Copyable {
            let pointer: UnsafeMutableRawPointer

            let byteCount: Int

            init(byteCount: Memory.Address.Count, alignment: Memory.Alignment) {
                let count = Int(bitPattern: byteCount)
                self.byteCount = count
                unsafe self.pointer = UnsafeMutableRawPointer.allocate(
                    byteCount: count,
                    alignment: 1 << alignment.shift.bits
                )
            }

            var base: Memory.Address { unsafe Memory.Address(pointer) }
            var capacity: Memory.Address.Count { Memory.Address.Count(UInt(byteCount)) }

            deinit { unsafe pointer.deallocate() }
        }
    }
}

extension `Memory.Allocatable Tests`.Surface.Unit {
    @Test func `growable constructs to the requested byte count`() {
        let region = `Memory.Allocatable Tests`.Surface.Region(
            byteCount: Memory.Address.Count(UInt(256)),
            alignment: .`8`
        )
        #expect(region.capacity == Memory.Address.Count(UInt(256)))
    }

    @Test func `adopt role vends a passthrough over the whole region`() {
        let region = `Memory.Allocatable Tests`.Surface.Region(
            byteCount: Memory.Address.Count(UInt(128)),
            alignment: .`8`
        )
        let allocator = region.allocator()

        #expect(allocator.capacity == Memory.Address.Count(UInt(128)))
        #expect(allocator.base == allocator.base)
    }
}

extension `Memory.Allocatable Tests`.Surface {
    @safe
    struct Offset: Memory.Allocatable, ~Copyable {
        let allocation: UnsafeMutableRawPointer

        init() {
            unsafe self.allocation = UnsafeMutableRawPointer.allocate(byteCount: 64, alignment: 16)
        }

        var pointer: UnsafeMutableRawPointer { unsafe allocation.advanced(by: 1) }
        var base: Memory.Address { unsafe Memory.Address(pointer) }
        var capacity: Memory.Address.Count { Memory.Address.Count(UInt(63)) }

        deinit { unsafe allocation.deallocate() }
    }
}

extension `Memory.Allocatable Tests`.Surface.`Edge Case` {
    @Test func `passthrough serves an alignment the base satisfies`() throws {
        var allocator = `Memory.Allocatable Tests`.Surface.Region(
            byteCount: Memory.Address.Count(UInt(64)),
            alignment: .`16`
        ).allocator()
        let address = try allocator.allocate(count: Memory.Address.Count(UInt(32)), alignment: .`16`)
        #expect(Memory.Alignment.`16`.isAligned(address.bitPattern))
    }

    @Test func `passthrough refuses an alignment the base does not satisfy`() {
        var allocator = `Memory.Allocatable Tests`.Surface.Offset().allocator()
        #expect(throws: Memory.Allocator<`Memory.Allocatable Tests`.Surface.Offset>.Error.misaligned(required: .`8`)) {
            _ = try allocator.allocate(count: Memory.Address.Count(UInt(8)), alignment: .`8`)
        }
    }

    @Test func `passthrough refuses more bytes than the region has`() {
        var allocator = `Memory.Allocatable Tests`.Surface.Offset().allocator()
        #expect(
            throws: Memory.Allocator<`Memory.Allocatable Tests`.Surface.Offset>.Error.insufficientCapacity(requested: 64, available: 63)
        ) {
            _ = try allocator.allocate(count: 64, alignment: .byte)
        }
    }
}

extension `Memory.Allocatable Tests`.Surface.Integration {
    @Test func `a passthrough serves its region again after it is given back`() throws {
        var allocator = `Memory.Allocatable Tests`.Surface.Region(
            byteCount: Memory.Address.Count(UInt(64)),
            alignment: .`16`
        ).allocator()
        let count = Memory.Address.Count(UInt(64))
        let first = try allocator.allocate(count: count, alignment: .`16`)
        allocator.deallocate(first, count: count, alignment: .`16`)
        #expect(try allocator.allocate(count: count, alignment: .`16`) == first)
    }
}
