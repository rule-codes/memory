public import Bit
public import Cardinal
public import Index
public import Ordinal
public import Tagged

@frozen
@usableFromInline
internal struct _PoolBitmap {

    @usableFromInline
    internal var words: [UInt]

    @inlinable
    internal init(capacity: Tagged<Bit, Cardinal>) {
        let count = Int(clamping: capacity.underlying.rawValue / UInt(UInt.bitWidth)) &+ 1
        self.words = [UInt](repeating: 0, count: count)
    }
}

extension _PoolBitmap {

    @inlinable
    internal mutating func insert(_ index: Index<Bit>) {
        let (word, mask) = Self.position(of: index)
        words[word] |= mask
    }

    @inlinable
    internal mutating func remove(_ index: Index<Bit>) -> Bool {
        let (word, mask) = Self.position(of: index)
        guard word < words.count, words[word] & mask != 0 else { return false }
        words[word] &= ~mask
        return true
    }

    @inlinable
    internal static func position(of index: Index<Bit>) -> (word: Int, mask: UInt) {
        let bit = UInt(bitPattern: Int(bitPattern: index))
        return (Int(bitPattern: bit / UInt(UInt.bitWidth)), 1 &<< bit)
    }

    @inlinable
    internal mutating func clearAll() {
        for i in words.indices {
            words[i] = 0
        }
    }
}
