public import Memory
public import Ratio

extension Ratio where From: ~Copyable & ~Escapable, To == Memory {

    @inlinable
    public static var stride: Self {
        .init(MemoryLayout<From>.stride)
    }
}
