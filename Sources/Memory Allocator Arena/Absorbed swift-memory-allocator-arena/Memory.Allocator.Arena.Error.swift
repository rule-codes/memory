#if MemoryAllocatorArena
    public import Memory

    extension Memory.Allocator.Arena where Resource: ~Copyable {

        // UNFROZEN: the failures of an arena may grow.
        public enum Error: Swift.Error, Equatable, Sendable {

            case insufficientCapacity(requested: Memory.Address.Count, available: Memory.Address.Count)
        }
    }
#endif
