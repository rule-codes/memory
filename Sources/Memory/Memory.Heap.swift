public import Cardinal
import Ordinal
public import Tagged

extension Memory {

    @frozen
    @safe
    public struct Heap: ~Copyable {

        @usableFromInline
        internal let _base: UnsafeMutableRawPointer

        @usableFromInline
        internal let _capacity: Memory.Address.Count

        @unsafe
        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: a Memory.Heap owns one raw allocation; adopting it and giving it up hand over that pointer itself.
        public init(adopting base: UnsafeMutableRawPointer, capacity: Memory.Address.Count) {
            precondition(
                capacity.underlying.rawValue <= UInt(Int.max),
                "Memory.Heap capacity exceeds Int.max"
            )
            unsafe self._base = base
            self._capacity = capacity
        }

        @inlinable
        deinit {

            unsafe _base.deallocate()
        }
    }
}

extension Memory.Heap {

    @unsafe
    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: a Memory.Heap owns one raw allocation; adopting it and giving it up hand over that pointer itself.
    public consuming func take() -> (base: UnsafeMutableRawPointer, capacity: Memory.Address.Count) {

        let result = unsafe (_base, _capacity)
        discard self
        return unsafe result
    }

    @inlinable
    public var bytes: Swift::RawSpan {
        @_lifetime(borrow self)
        borrowing get {
            let span = unsafe Swift::RawSpan(_unsafeStart: _base, byteCount: Int(bitPattern: _capacity))
            return unsafe _overrideLifetime(span, borrowing: self)
        }
    }
}

// swift-linter:disable:next unchecked sendable without reason
// REASON: a Heap is ~Copyable and is the one owner of its allocation, so the pointer moves with it.
extension Memory.Heap: @unchecked Swift::Sendable {}
