#if MemoryAllocatorArena
    public import Memory

    extension Memory.Allocator.Arena: Memory.Allocator.`Protocol` where Resource: ~Copyable {

        @inlinable
        public mutating func allocate(
            count: Memory.Address.Count,
            alignment: Memory.Alignment
        ) throws(Self.Error) -> Memory.Address {
            let capacity = self.capacity
            let start = self.start
            let (currentAddress, addressOverflow) = start.bitPattern.addingReportingOverflow(
                UInt(bitPattern: Int(bitPattern: cursor))
            )
            guard !addressOverflow else {
                throw .insufficientCapacity(requested: count, available: .zero)
            }

            let (alignedAddress, roundingOverflow) = alignment.align(upReportingOverflow: currentAddress)
            guard !roundingOverflow,
                let offset = Int(exactly: alignedAddress &- start.bitPattern)
            else {
                throw .insufficientCapacity(requested: count, available: .zero)
            }

            let alignedCursor = Memory.Address.Count(_unchecked: Cardinal(UInt(bitPattern: offset)))

            let endCursor: Memory.Address.Count
            do throws(Cardinal.Error) {
                endCursor = try alignedCursor.add.exact(count)
            } catch {
                throw .insufficientCapacity(requested: count, available: .zero)
            }
            guard endCursor <= capacity else {
                throw .insufficientCapacity(
                    requested: count,
                    available: capacity.subtract.saturating(alignedCursor)
                )
            }

            let (_, extentOverflow) = start.bitPattern.addingReportingOverflow(
                UInt(bitPattern: Int(bitPattern: endCursor))
            )
            guard !extentOverflow else {
                throw .insufficientCapacity(requested: count, available: .zero)
            }

            cursor = endCursor

            return Memory.Address(_unchecked: Ordinal(alignedAddress))
        }

        @inlinable
        public mutating func deallocate(
            _ address: Memory.Address,
            count: Memory.Address.Count,
            alignment: Memory.Alignment
        ) {

        }
    }
#endif
