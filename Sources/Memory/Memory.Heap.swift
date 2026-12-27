public import Cardinal
import Ordinal
public import Tagged

extension Memory {

    @frozen
    @safe
    public struct Heap: ~Copyable {

        @usableFromInline
        internal let _base: Memory.Address

        @usableFromInline
        internal let _capacity: Extent

        @unsafe
        @inlinable
        public init(adopting region: UnsafeMutableRawBufferPointer) {
            if let base = region.baseAddress {
                unsafe self._base = Memory.Address(base)
            } else {
                self._base = Memory.Address(_unchecked: Ordinal(1))
            }
            self._capacity = Extent(clamping: Memory.Address.Count(UInt(bitPattern: region.count)))
        }

        @inlinable
        deinit {
            guard _capacity.bytes != 0 else { return }
            unsafe _pointer.deallocate()
        }
    }
}

extension Memory.Heap {

    @inlinable
    internal var _pointer: UnsafeMutableRawPointer {
        unsafe UnsafeMutableRawPointer(unchecked: _base)
    }
}

extension Memory.Heap {

    @unsafe
    @inlinable
    public consuming func take() -> (base: UnsafeMutableRawPointer, capacity: Memory.Address.Count) {

        let result = unsafe (_pointer, _capacity.count)
        discard self
        return unsafe result
    }

    @inlinable
    public var bytes: Swift::RawSpan {
        @_lifetime(borrow self)
        borrowing get {
            let span = unsafe Swift::RawSpan(_unsafeStart: _pointer, byteCount: _capacity.bytes)
            return unsafe _overrideLifetime(span, borrowing: self)
        }
    }
}

// SAFETY: a Heap is ~Copyable and is the one owner of its allocation, so the pointer moves with it.
extension Memory.Heap: Swift::Sendable {}
