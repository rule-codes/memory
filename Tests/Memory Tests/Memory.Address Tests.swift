import Memory
import Standard_Library_Extensions_Test_Support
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
        let typed: (UnsafePointer<Owned>?) throws(Memory.Address.Error) -> Memory.Address = unsafe Memory.Address.init
        #expect(throws: Memory.Address.Error.null) { try typed(nil) }
        let mutable: UnsafeMutablePointer<Int>? = nil
        #expect(throws: Memory.Address.Error.null) { unsafe try Memory.Address(mutable) }
    }

    @Test func `an optional raw pointer gives the address the pointer gives`() throws {
        let pointer = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
        defer { unsafe pointer.deallocate() }
        let optional: UnsafeRawPointer? = UnsafeRawPointer(pointer)
        #expect(unsafe try Memory.Address(optional) == Memory.Address(pointer))
    }

    @Test func `the null address has no pointer`() {
        let null = Memory.Address(_unchecked: Ordinal(0))
        #expect(unsafe null.pointer == nil)
        #expect(unsafe UnsafeRawPointer(null) == nil)
        #expect(unsafe UnsafeMutableRawPointer(null) == nil)
        let tagged = Tagged<Buffer, Memory.Address>(_unchecked: null)
        #expect(unsafe UnsafeRawPointer(tagged) == nil)
        #expect(unsafe UnsafeMutableRawPointer(tagged) == nil)
    }

    @Test(.hang) func `an unchecked conversion of the null address stops the process`() async {
        await #expect(processExitsWith: .failure) {
            _ = unsafe UnsafeRawPointer(unchecked: Memory.Address(_unchecked: Ordinal(0)))
        }
        await #expect(processExitsWith: .failure) {
            _ = unsafe UnsafeMutableRawPointer(unchecked: Memory.Address(_unchecked: Ordinal(0)))
        }
        #expect(unsafe UnsafeRawPointer(unchecked: Memory.Address(_unchecked: Ordinal(1))) == UnsafeRawPointer(bitPattern: 1))
        #expect(unsafe UnsafeMutableRawPointer(unchecked: Memory.Address(_unchecked: Ordinal(1))) == UnsafeMutableRawPointer(bitPattern: 1))
    }

    @Test func `a tagged address gives the pointer its address gives`() {
        let pointer = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
        defer { unsafe pointer.deallocate() }
        let address = Tagged<Buffer, Memory.Address>(_unchecked: unsafe Memory.Address(pointer))
        #expect(unsafe UnsafeMutableRawPointer(address) == pointer)
        #expect(unsafe UnsafeRawPointer(address) == UnsafeRawPointer(pointer))
    }
}
