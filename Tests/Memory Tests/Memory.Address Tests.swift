import Memory
import Tagged
import Testing

@Suite struct `Memory.Address Tests` {
    private enum Buffer {}

    private struct Owned: ~Copyable {}

    @Test func `an address is the same from every kind of pointer to it`() throws {
        let pointer = UnsafeMutablePointer<Int>.allocate(capacity: 1)
        defer { unsafe pointer.deallocate() }
        let address = unsafe Memory.Address(UnsafeRawPointer(pointer))
        #expect(unsafe Memory.Address(UnsafePointer(pointer)) == address)
        let raw: UnsafeMutableRawPointer? = UnsafeMutableRawPointer(pointer)
        #expect(unsafe try Memory.Address(raw) == address)
    }

    @Test func `a pointer to a move-only value has the address of that value`() {
        let pointer = UnsafeMutablePointer<Owned>.allocate(capacity: 1)
        defer { unsafe pointer.deallocate() }
        #expect(unsafe Memory.Address(UnsafePointer(pointer)) == Memory.Address(UnsafeMutableRawPointer(pointer)))
    }

    @Test func `no address is made of a null pointer`() {
        let raw: UnsafeMutableRawPointer? = nil
        #expect(throws: Memory.Address.Error.null) { unsafe try Memory.Address(raw) }
    }

    @Test func `a tagged address gives the pointer its address gives`() {
        let pointer = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
        defer { unsafe pointer.deallocate() }
        let address = Tagged<Buffer, Memory.Address>(_unchecked: unsafe Memory.Address(pointer))
        #expect(unsafe UnsafeMutableRawPointer(address) == pointer)
        #expect(unsafe UnsafeRawPointer(address) == UnsafeRawPointer(pointer))
    }
}
