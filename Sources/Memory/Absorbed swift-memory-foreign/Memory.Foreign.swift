#if Foreign

    extension Memory {

        @frozen
        @safe
        public struct Foreign: ~Copyable {

            @usableFromInline
            internal let _region: UnsafeMutableRawBufferPointer

            @usableFromInline
            internal let _finalizer: (UnsafeMutableRawBufferPointer) -> Void

            @usableFromInline
            internal var _owns: Bool

            @unsafe @inlinable
            public init(
                adopting region: UnsafeMutableRawBufferPointer,
                finalizer: @escaping (UnsafeMutableRawBufferPointer) -> Void
            ) {
                unsafe self._region = region
                unsafe self._finalizer = finalizer
                self._owns = true
            }

            deinit {
                if _owns { unsafe _finalizer(_region) }
            }
        }
    }

    extension Memory.Foreign {

        @unsafe
        @inlinable
        public consuming func take() -> (
            region: UnsafeMutableRawBufferPointer,
            finalizer: (UnsafeMutableRawBufferPointer) -> Void
        ) {
            _owns = false
            return unsafe (_region, _finalizer)
        }
    }
#endif
