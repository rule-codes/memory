public import Bit
public import Cardinal
import Carrier
public import Index
public import Ordinal
import Property
public import Tagged

extension Memory.Allocator where Resource: ~Copyable {

    @frozen public struct Pool: ~Copyable {

        @usableFromInline internal var backing: Resource

        @usableFromInline internal let _slotStride: Int

        @usableFromInline internal let _slotAlignment: Memory.Alignment

        @usableFromInline internal let _capacity: Memory.Pool.Count

        @usableFromInline internal var _allocated: UInt

        @usableFromInline internal var _freeHead: Index<Slot>

        @usableFromInline internal var _nextUnused: Index<Slot>

        @usableFromInline internal var _allocationBits: _PoolBitmap

        @usableFromInline
        internal init(
            adopting backing: consuming Resource,
            slotStride: Int,
            slotAlignment: Memory.Alignment,
            capacity: Memory.Pool.Count,
            freeHead: Index<Slot>,
            nextUnused: Index<Slot>,
            allocationBits: consuming _PoolBitmap
        ) {
            self.backing = backing
            self._slotStride = slotStride
            self._slotAlignment = slotAlignment
            self._capacity = capacity
            self._allocated = 0
            self._freeHead = freeHead
            self._nextUnused = nextUnused
            self._allocationBits = allocationBits
        }
    }
}

extension Memory.Allocator.Pool where Resource: ~Copyable {

    public typealias Slot = Memory.Pool.Slot

    public typealias Error = Memory.Pool.Error
}

extension Memory.Allocator.Pool: Sendable where Resource: ~Copyable & Sendable {}

extension Memory.Allocator.Pool where Resource: ~Copyable {

    @inlinable
    public init(
        carving backing: consuming Resource,
        slotSize: Memory.Address.Count,
        slotAlignment: Memory.Alignment
    ) throws(Error) {
        let minimumSlotSize = Memory.Address.Count(UInt(MemoryLayout<Index<Slot>>.size))
        guard slotSize >= minimumSlotSize else {
            throw .slotSizeTooSmall(requested: slotSize, minimum: minimumSlotSize)
        }
        guard slotAlignment.isAligned(backing.base.bitPattern) else {
            throw .backingMisaligned(required: slotAlignment)
        }

        let rounded = slotAlignment.align(upReportingOverflow: slotSize.underlying.rawValue)
        let backingBytes = Int(clamping: backing.capacity.underlying.rawValue)
        let end = backing.base.bitPattern.addingReportingOverflow(UInt(bitPattern: backingBytes))
        guard backing.base.bitPattern != 0, !end.overflow, !rounded.overflow,
            let slotStride = Int(exactly: rounded.partialValue), slotStride > 0,
            backingBytes >= slotStride
        else {
            throw .invalidCapacity
        }
        let capacity = Memory.Pool.Count(UInt(bitPattern: backingBytes / slotStride))

        self.init(
            adopting: backing,
            slotStride: slotStride,
            slotAlignment: slotAlignment,
            capacity: capacity,
            freeHead: capacity.map(Ordinal.init),
            nextUnused: .zero,
            allocationBits: _PoolBitmap(capacity: capacity.retag(Bit.self))
        )
    }
}

extension Memory.Allocator.Pool where Resource: ~Copyable {

    @inlinable
    package var _base: Memory.Address { backing.base }

    @inlinable
    package func _address(at index: Index<Slot>) -> Memory.Address {
        let offset = Int(bitPattern: index) &* _slotStride
        return Memory.Address(_unchecked: Ordinal(_base.bitPattern &+ UInt(bitPattern: offset)))
    }

    @inlinable
    package func _pointer(at index: Index<Slot>) -> UnsafeMutableRawPointer {
        unsafe UnsafeMutableRawPointer(unchecked: _address(at: index))
    }

    @inlinable
    package var _sentinel: Index<Slot> { _capacity.map(Ordinal.init) }
}

extension Memory.Allocator.Pool where Resource: ~Copyable {

    @inlinable
    public var capacity: Memory.Pool.Count { _capacity }

    @inlinable
    public var allocated: Memory.Pool.Count { Memory.Pool.Count(_allocated) }

    @inlinable
    public var available: Memory.Pool.Count {
        _capacity.subtract.saturating(allocated)
    }

    @inlinable
    public var isExhausted: Bool {
        _freeHead == _sentinel && _nextUnused >= _sentinel
    }
}

extension Memory.Allocator.Pool where Resource: ~Copyable {

    @inlinable
    @inline(__always)
    public mutating func allocate() throws(Error) -> Index<Slot> {

        let end = _sentinel
        let isReused = _freeHead != end
        let slot = isReused ? _freeHead : _nextUnused
        guard slot < end else {
            throw isReused ? .foreignPointer : .exhausted(capacity: _capacity)
        }

        if isReused {
            _freeHead = unsafe _pointer(at: slot).loadUnaligned(as: Index<Slot>.self)
        } else {
            _nextUnused = slot.successor.saturating()
        }
        _allocated &+= 1
        _allocationBits.insert(slot.retag(Bit.self))
        return slot
    }

    @inlinable
    public mutating func deallocate(at slot: Index<Slot>) throws(Error) {
        guard _allocationBits.remove(slot.retag(Bit.self)) else {
            throw .doubleFree
        }

        unsafe _pointer(at: slot).storeBytes(of: _freeHead, as: Index<Slot>.self)
        _freeHead = slot
        _allocated &-= 1
    }
}

extension Memory.Allocator.Pool where Resource: ~Copyable {

    @unsafe
    @inlinable
    public mutating func deallocate(_ pointer: UnsafeMutableRawPointer) throws(Error) {
        guard let slot = unsafe index(for: pointer) else {
            throw .foreignPointer
        }
        try deallocate(at: slot)
    }

    @inlinable
    public mutating func reset() {
        _freeHead = _sentinel
        _nextUnused = .zero
        _allocated = 0
        _allocationBits.clearAll()
    }
}

extension Memory.Allocator.Pool where Resource: ~Copyable {

    @unsafe
    @inlinable
    public func pointer(at index: Index<Slot>) -> UnsafeMutableRawPointer {
        precondition(index < _capacity, "Slot index out of bounds")
        return unsafe _pointer(at: index)
    }

    @unsafe
    @inlinable
    public func index(for pointer: UnsafeMutableRawPointer) -> Index<Slot>? {
        let (offset, isBelow) = UInt(bitPattern: pointer).subtractingReportingOverflow(_base.bitPattern)
        guard !isBelow else { return nil }

        let (quotient, remainder) = offset.quotientAndRemainder(dividingBy: UInt(bitPattern: _slotStride))
        let slot = Index<Slot>(_unchecked: Ordinal(quotient))
        guard remainder == 0, slot < _capacity else { return nil }
        return slot
    }
}
