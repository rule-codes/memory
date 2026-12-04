#if Map
    extension Memory {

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

            @available(*, deprecated, renamed: "init(region:offset:length:access:sharing:safety:lockToken:unmap:)")
            public init(
                region: Memory.Map.Region?,
                offsetDelta: Memory.Address.Count,
                userLength: Memory.Address.Count,
                access: Access,
                sharing: Sharing,
                safety: Safety,
                lockToken: consuming Memory.Lock.Token?,
                unmap: @escaping (Memory.Map.Region) -> Void
            ) {
                self.init(
                    region: region,
                    offset: offsetDelta,
                    length: userLength,
                    access: access,
                    sharing: sharing,
                    safety: safety,
                    lockToken: lockToken,
                    unmap: unmap
                )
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

        @available(*, deprecated, renamed: "offset")
        public var offsetDelta: Memory.Address.Count { offset }

        @available(*, deprecated, renamed: "length")
        public var userLength: Memory.Address.Count { length }

        @available(*, deprecated, renamed: "_offset")
        @_spi(MemoryInternal)
        public var _offsetDelta: Memory.Address.Count { _offset }

        @available(*, deprecated, renamed: "_length")
        @_spi(MemoryInternal)
        public var _userLength: Memory.Address.Count { _length }
    }
#endif
