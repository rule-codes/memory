#if Map
    extension Memory {

        // swift-linter:disable:next unfrozen public type
        // REASON: memory-mapping reads its stored properties through SPI, and a frozen struct cannot hold SPI stored properties.
        public struct Map: ~Copyable {

            @_spi(MemoryInternal)
            public var _region: Memory.Map.Region?

            @_spi(MemoryInternal)
            public let _offset: Memory.Address.Count

            @_spi(MemoryInternal)
            public let _length: Memory.Address.Count

            @_spi(MemoryInternal)
            public var access: Access

            public let sharing: Sharing

            public let safety: Safety

            @_spi(MemoryInternal)
            public var _lockToken: Memory.Lock.Token?

            @_spi(MemoryInternal)
            public let _unmap: (Memory.Map.Region) -> Void

            public init(
                region: Memory.Map.Region?,
                offset: Memory.Address.Count,
                length: Memory.Address.Count,
                access: Access,
                sharing: Sharing,
                safety: Safety,
                lockToken: consuming Memory.Lock.Token?,
                unmap: @escaping (Memory.Map.Region) -> Void
            ) {
                self._region = region
                self._offset = offset
                self._length = length
                self.access = access
                self.sharing = sharing
                self.safety = safety
                self._lockToken = lockToken
                self._unmap = unmap
            }

            deinit {
                guard let region = _region else { return }
                _unmap(region)
            }
        }
    }

    extension Memory.Map {

        public var region: Memory.Map.Region? { _region }

        public var offset: Memory.Address.Count { _offset }

        public var length: Memory.Address.Count { _length }
    }
#endif
