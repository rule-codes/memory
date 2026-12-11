#if MemoryInline
    public import Memory

    extension Memory {

        @frozen public struct Inline<let n: Int>: ~Copyable {

            @usableFromInline
            package var _deinitWorkaround: AnyObject? = nil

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
            do {
                return try Memory.Alignment(Cardinal(UInt(MemoryLayout<AnyObject?>.alignment)))
            } catch {
                preconditionFailure("A type's alignment is a power of two")
            }
        }
    }

    // swift-linter:disable:next unchecked sendable without reason
    // REASON: an Inline is ~Copyable, holds its bytes in place, and its one reference is always nil.
    extension Memory.Inline: @unchecked Sendable {}
#endif
