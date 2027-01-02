public import Memory

extension Memory {
    public enum Laws {}
}

extension Memory.Laws {
    public static func alignment<A: Memory.Alignable>(of _: A.Type) -> Bool {
        A.alignment == A.alignment
    }

    public static func region<R: Memory.Region & ~Copyable>(_ region: borrowing R) -> Bool {
        let base = region.base
        let capacity = region.capacity
        return unsafe Memory.Address(region.pointer) == base && region.base == base && region.capacity == capacity
    }

    public static func growth<G: Memory.Growable & ~Copyable>(
        _: G.Type,
        byteCount: Memory.Address.Count,
        alignment: Memory.Alignment
    ) -> Bool {
        let region = G(byteCount: byteCount, alignment: alignment)
        return region.capacity >= byteCount && (unsafe alignment.isAligned(region.pointer))
    }

    public static func allocator<R: Memory.Allocatable & ~Copyable>(_ resource: consuming R) -> Bool {
        let capacity = resource.capacity
        let allocator = resource.allocator()
        return allocator.capacity == capacity
    }

    public static func allocation<A: Memory.Allocating & ~Copyable>(
        _ allocator: inout A,
        count: Memory.Address.Count,
        alignment: Memory.Alignment
    ) -> Bool {
        do throws(A.Error) {
            for _ in 0..<2 {
                let address = try allocator.allocate(count: count, alignment: alignment)
                let aligned = unsafe alignment.isAligned(UnsafeMutableRawPointer(unchecked: address))
                allocator.deallocate(address, count: count, alignment: alignment)
                guard aligned else { return false }
            }
            return true
        } catch {
            return false
        }
    }
}
