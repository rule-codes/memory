#if MemoryInline
    public import Memory

    extension Memory {

        @frozen public struct Inline<let n: Int>: ~Copyable {

            @usableFromInline
            package var _deinitWorkaround: (any AnyObject & Sendable)? = nil

            @usableFromInline
            package var _storage: _Raw

            @inlinable
            public init() {
                self._deinitWorkaround = nil
                self._storage = _Raw()
            }
        }
    }

    extension Memory.Inline {

        @inlinable
        package static var _alignment: Memory.Alignment {
            Memory.Alignment(of: AnyObject?.self)
        }
    }

    extension Memory.Inline: Sendable {}
#endif
