extension Memory.Allocator where Resource: ~Copyable {

    // UNFROZEN: the ways an allocator refuses a request may grow.
    public enum Error: Swift.Error, Hashable {

        case insufficientCapacity(requested: Memory.Address.Count, available: Memory.Address.Count)

        case misaligned(required: Memory.Alignment)
    }
}
