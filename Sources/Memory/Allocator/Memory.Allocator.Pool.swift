public import Bit
public import Cardinal
import Carrier
public import Difference
public import Index
public import Ordinal
import Property
public import Ratio
public import Tagged

extension Memory.Allocator where Resource: ~Copyable {

    @frozen public struct Pool: ~Copyable {

        @usableFromInline internal var backing: Resource

        @usableFromInline internal let _slotStride: Ratio<Slot, Memory>

        @usableFromInline internal let _slotAlignment: Memory.Alignment

        @usableFromInline internal let _capacity: Memory.Pool.Count

        @usableFromInline internal var _allocated: Memory.Pool.Count

        @usableFromInline internal var _freeHead: Index<Slot>

        @usableFromInline internal var _nextUnused: Index<Slot>

        @usableFromInline internal var _allocationBits: _PoolBitmap

        @usableFromInline
        internal init(
            adopting backing: consuming Resource,
            slotStride: Ratio<Slot, Memory>,
            slotAlignment: Memory.Alignment,
            capacity: Memory.Pool.Count,
            allocated: Memory.Pool.Count,
            freeHead: Index<Slot>,
            nextUnused: Index<Slot>,
            allocationBits: consuming _PoolBitmap
        ) {
            self.backing = backing
            self._slotStride = slotStride
            self._slotAlignment = slotAlignment
            self._capacity = capacity
            self._allocated = allocated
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

        let slotStride = {
            do {
                return try Ratio<Slot, Memory>(
                    numerator: UInt128(slotAlignment.align(up: UInt(bitPattern: Int(bitPattern: slotSize))))
                )
            } catch {
                preconditionFailure("A slot stride at least the minimum slot size is a valid ratio")
            }
        }()

        let backingCapacity = backing.capacity
        let (capacity, _) = {
            do {
                return try slotStride.quotientAndRemainder(dividing: backingCapacity)
            } catch {
                preconditionFailure("A nonzero slot stride divides the backing capacity")
            }
        }()
        guard capacity > .zero else {
            throw .invalidCapacity
        }

        self.init(
            adopting: backing,
            slotStride: slotStride,
            slotAlignment: slotAlignment,
            capacity: capacity,
            allocated: .zero,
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
    package func _pointer(at index: Index<Slot>) -> UnsafeMutableRawPointer {

        let slotStride = _slotStride
        let byteOffset = {
            do {
                return try Int((Index<Slot>.Offset(fromZero: index) * slotStride).underlying)
            } catch {
                preconditionFailure("A slot offset is representable as Int")
            }
        }()
        let address = Memory.Address(_unchecked: Ordinal(_base.bitPattern &+ UInt(bitPattern: byteOffset)))
        return unsafe UnsafeMutableRawPointer(address)
    }

    @inlinable
    package var _sentinel: Index<Slot> { _capacity.map(Ordinal.init) }
}

extension Memory.Allocator.Pool where Resource: ~Copyable {

    @inlinable
    public var capacity: Memory.Pool.Count { _capacity }

    @inlinable
    public var allocated: Memory.Pool.Count { _allocated }

    @inlinable
    public var available: Memory.Pool.Count {
        _capacity.subtract.saturating(_allocated)
    }

    @inlinable
    public var isExhausted: Bool {
        _freeHead == _sentinel && _nextUnused >= _sentinel
    }
}

extension Memory.Allocator.Pool where Resource: ~Copyable {

    @inlinable
    public mutating func allocate() throws(Error) -> Index<Slot> {

        if _freeHead != _sentinel {
            let slot = _freeHead

            _freeHead = unsafe _pointer(at: slot).load(as: Index<Slot>.self)
            _allocationBits[slot.retag(Bit.self)] = true
            _allocated += .one
            return slot
        }

        guard _nextUnused < _sentinel else {
            throw .exhausted(capacity: _capacity)
        }

        let slot = _nextUnused
        _nextUnused += .one
        _allocationBits[slot.retag(Bit.self)] = true
        _allocated += .one
        return slot
    }

    @inlinable
    public mutating func deallocate(at slot: Index<Slot>) throws(Error) {
        let bitIndex = slot.retag(Bit.self)
        guard _allocationBits[bitIndex] else {
            throw .doubleFree
        }

        _allocationBits[bitIndex] = false

        unsafe _pointer(at: slot).storeBytes(of: _freeHead, as: Index<Slot>.self)
        _freeHead = slot
        _allocated = _allocated.subtract.saturating(.one)
    }
}

extension Memory.Allocator.Pool where Resource: ~Copyable {

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: an allocator hands out and takes back raw pointers to its slots; the pointer is its result.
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
        _allocated = .zero
        _allocationBits.clearAll()
    }
}

extension Memory.Allocator.Pool where Resource: ~Copyable {

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: an allocator hands out and takes back raw pointers to its slots; the pointer is its result.
    public func pointer(at index: Index<Slot>) -> UnsafeMutableRawPointer {
        precondition(index < _capacity, "Slot index out of bounds")
        return unsafe _pointer(at: index)
    }

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: an allocator hands out and takes back raw pointers to its slots; the pointer is its result.
    public func index(for pointer: UnsafeMutableRawPointer) -> Index<Slot>? {

        let rawOffset = unsafe pointer - UnsafeMutableRawPointer(_base)
        guard rawOffset >= 0 else { return nil }

        let byteCount = Memory.Address.Count(UInt(rawOffset))
        guard byteCount < _capacity * _slotStride else { return nil }

        let slotStride = _slotStride
        let (slotCount, remainder) = {
            do {
                return try slotStride.quotientAndRemainder(dividing: byteCount)
            } catch {
                preconditionFailure("A nonzero slot stride divides a byte count")
            }
        }()
        guard remainder == .zero else { return nil }

        return slotCount.map(Ordinal.init)
    }
}
