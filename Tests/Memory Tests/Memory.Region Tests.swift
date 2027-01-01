import Memory
import Standard_Library_Extensions_Test_Support
import Testing

enum `Memory.Region Tests` {}

extension `Memory.Region Tests` {
    @Suite
    struct `Heap regions preserve aligned allocation ownership and typed borrow failures` {
        @Test(arguments: [1, 2, 4, 8, 16, 512, 4096])
        func `allocation satisfies its requested alignment`(_ magnitude: Int) throws {
            let alignment = try Memory.Alignment(Cardinal(UInt(clamping: magnitude)))
            let heap = Memory.Heap(byteCount: 37, alignment: alignment)
            #expect(alignment.isAligned(heap.base.bitPattern))
            #expect(heap.capacity == 37)
            let count = heap.bytes.byteCount
            #expect(count == 37)
        }

        @Test(arguments: [0, 64] as [UInt])
        func `the pointer of a heap region and of its allocator is the base address`(_ count: UInt) {
            let heap = Memory.Heap(byteCount: Memory.Address.Count(count), alignment: .`8`)
            #expect(unsafe Memory.Address(heap.pointer) == heap.base)
            let allocator = Memory.Allocator(heap)
            #expect(unsafe Memory.Address(allocator.pointer) == allocator.base)
        }

        @Test
        func `zero length allocation remains an owned empty region`() {
            let heap = Memory.Heap(byteCount: 0, alignment: .byte)
            #expect(heap.capacity == .zero)
            let count = heap.bytes.byteCount
            #expect(count == 0)
        }

        @Test
        func `taking an allocation transfers its bytes and capacity without freeing them`() {
            let heap = Memory.Heap(byteCount: 4, alignment: .byte)
            let address = heap.base
            unsafe UnsafeMutableRawPointer(unchecked: address).storeBytes(of: UInt32(0x1234_5678), as: UInt32.self)
            let region = unsafe heap.take()
            defer { unsafe region.base.deallocate() }
            #expect(unsafe Memory.Address(region.base) == address)
            #expect(unsafe region.capacity == 4)
            #expect(unsafe region.base.loadUnaligned(as: UInt32.self) == 0x1234_5678)
        }

        @Test
        func `adoption retains the original allocation and capacity`() {
            let pointer = UnsafeMutableRawPointer.allocate(byteCount: 8, alignment: 8)
            unsafe pointer.storeBytes(of: UInt64(42), as: UInt64.self)
            let heap = unsafe Memory.Heap(adopting: UnsafeMutableRawBufferPointer(start: pointer, count: 8))
            #expect(unsafe heap.base == Memory.Address(pointer))
            let value = unsafe heap.bytes.unsafeLoad(as: UInt64.self)
            #expect(value == 42)
        }

        @Test(.hang)
        func `allocation rejects capacities beyond the signed pointer extent`() async {
            await #expect(processExitsWith: .failure) {
                let capacity = Memory.Address.Count(_unchecked: Cardinal(UInt(Int.max) + 1))
                _ = Memory.Heap(byteCount: capacity, alignment: .byte)
            }
        }

        @Test(.hang)
        func `allocation rejects an alignment that no pointer distance reaches`() async {
            await #expect(processExitsWith: .failure) {
                _ = Memory.Heap(byteCount: 1, alignment: try Memory.Alignment(Cardinal(UInt(1) << (UInt.bitWidth - 1))))
            }
        }

        @Test
        func `an optional heap takes no more room than a heap`() {
            #expect(MemoryLayout<Memory.Heap>.stride == 2 * MemoryLayout<UInt>.stride)
            #expect(MemoryLayout<Memory.Heap?>.stride == MemoryLayout<Memory.Heap>.stride)
        }

        @Test
        func `a heap in an optional keeps its capacity and leaves nil behind`() {
            var slot: Memory.Heap? = Memory.Heap(byteCount: 37, alignment: .byte)
            let capacity = slot.take()?.capacity
            #expect(capacity == 37)
            let isEmpty = slot == nil
            #expect(isEmpty)
        }

        @Test(arguments: [0, 1, 0xFF, 0x100, 0xFFFF, 0x1_0000, Int.max / 3, Int.max - 1, Int.max])
        func `a heap keeps every capacity an Int holds`(_ count: Int) {
            let base = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
            defer { unsafe base.deallocate() }
            let expected = Memory.Address.Count(UInt(bitPattern: count))
            let heap = unsafe Memory.Heap(adopting: UnsafeMutableRawBufferPointer(start: base, count: count))
            #expect(heap.capacity == expected)
            let region = unsafe heap.take()
            #expect(unsafe region.base == base)
            #expect(unsafe region.capacity == expected)
        }

        @Test
        func `adopting an empty buffer owns no memory`() {
            let heap = unsafe Memory.Heap(adopting: UnsafeMutableRawBufferPointer(start: nil, count: 0))
            #expect(heap.capacity == .zero)
            #expect(heap.base.bitPattern != 0)
            let count = heap.bytes.byteCount
            #expect(count == 0)
        }
    }
}

extension `Memory.Region Tests` {
    @Suite
    struct `Memory addresses preserve pointer bits and alignments validate rounded extents` {
        @Test
        func `optional pointer conversion rejects null with the owning address error`() {
            let pointer: UnsafeRawPointer? = nil
            #expect(throws: Memory.Address.Error.null) {
                _ = try unsafe Memory.Address(pointer)
            }
        }

        @Test
        func `address conversions preserve pointer bits`() {
            let pointer = UnsafeMutableRawPointer.allocate(byteCount: 8, alignment: 8)
            defer { unsafe pointer.deallocate() }
            let address = unsafe Memory.Address(pointer)
            #expect(address.bitPattern == UInt(bitPattern: pointer))
            #expect(unsafe address.pointer == UnsafeRawPointer(pointer))
            #expect(unsafe UnsafeMutableRawPointer(address) == pointer)
            #expect(unsafe UnsafeRawPointer(address) == UnsafeRawPointer(pointer))
        }

        @Test(arguments: [0, 3, 6, UInt(Int.max), UInt.max])
        func `alignment rejects zero and nonpowers of two`(_ magnitude: UInt) {
            #expect(throws: Memory.Alignment.Error.notPowerOfTwo(Int(clamping: magnitude))) {
                _ = try Memory.Alignment(Cardinal(magnitude))
            }
        }

        @Test
        func `a pointer is aligned to what divides its address`() {
            let pointer = UnsafeMutableRawPointer.allocate(byteCount: 32, alignment: 16)
            defer { unsafe pointer.deallocate() }
            #expect(unsafe Memory.Alignment.`16`.isAligned(pointer))
            #expect(unsafe !Memory.Alignment.`16`.isAligned(pointer + 8))
            #expect(unsafe Memory.Alignment.`8`.isAligned(UnsafeRawPointer(pointer + 8)))
            #expect(unsafe !Memory.Alignment.`8`.isAligned(UnsafeRawPointer(pointer + 4)))
        }

        @Test
        func `rounding preserves aligned values and brackets ordinary values`() {
            let alignment = Memory.Alignment.`16`
            for value: UInt in 0..<256 {
                let lower = alignment.align(down: value)
                let upper = alignment.align(up: value)
                #expect(lower <= value && value <= upper)
                #expect(alignment.isAligned(lower) && alignment.isAligned(upper))
                #expect(upper - lower < 32)
            }
        }

        @Test
        func `rounding retains fixed width wrapping at the unsigned boundary`() {
            let alignment = Memory.Alignment.`16`
            #expect(alignment.align(up: UInt8.max) == 0)
            #expect(alignment.align(down: UInt8.max) == 240)
            #expect(alignment.align(up: Int8(-17)) == -16)
            #expect(alignment.align(down: Int8(-17)) == -32)
        }
    }
}

extension `Memory.Region Tests`.`Memory addresses preserve pointer bits and alignments validate rounded extents` {
    @Test
    func `typed pointer conversion accepts noncopyable pointees`() throws {
        struct Payload: ~Copyable { let value: Int }
        var payload = Payload(value: 42)
        try withUnsafeMutablePointer(to: &payload) { mutable in
            let immutable = unsafe UnsafePointer(mutable)
            let address = unsafe Memory.Address(mutable)
            #expect(unsafe Memory.Address(immutable) == address)
            let optionalMutable = try unsafe Memory.Address(Optional(mutable))
            let optionalImmutable = try unsafe Memory.Address(Optional(immutable))
            #expect(optionalMutable == address)
            #expect(optionalImmutable == address)
            #expect(unsafe mutable.pointee.value == 42)
        }
    }
}
