public import Index

extension Memory.Pool {

    public protocol `Protocol`: ~Copyable {

        var capacity: Memory.Pool.Count { get }

        @unsafe func pointer(at index: Index::Index<Memory.Pool.Slot>) -> UnsafeMutableRawPointer

        mutating func allocate() throws(Memory.Pool.Error) -> Index::Index<Memory.Pool.Slot>

        mutating func deallocate(at slot: Index::Index<Memory.Pool.Slot>) throws(Memory.Pool.Error)
    }
}

extension Memory.Pool.`Protocol` where Self: ~Copyable {

    @available(*, deprecated, renamed: "allocate()")
    public mutating func allocateSlot() throws(Memory.Pool.Error) -> Index::Index<Memory.Pool.Slot> {
        try allocate()
    }
}

extension Memory {

    public typealias Pooling = Memory.Pool.`Protocol`
}
