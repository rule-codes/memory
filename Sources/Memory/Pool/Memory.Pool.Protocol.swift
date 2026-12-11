public import Index

extension Memory.Pool {

    public protocol `Protocol`: ~Copyable {

        var capacity: Memory.Pool.Count { get }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: a pool hands out raw pointers to its slots; the pointer is the requirement's result.
        @unsafe func pointer(at index: Index::Index<Memory.Pool.Slot>) -> UnsafeMutableRawPointer

        mutating func allocate() throws(Memory.Pool.Error) -> Index::Index<Memory.Pool.Slot>

        mutating func deallocate(at slot: Index::Index<Memory.Pool.Slot>) throws(Memory.Pool.Error)
    }
}

extension Memory {

    public typealias Pooling = Memory.Pool.`Protocol`
}
