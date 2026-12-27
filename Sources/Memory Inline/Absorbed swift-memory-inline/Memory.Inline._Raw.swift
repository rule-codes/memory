#if MemoryInline
    public import Memory

    extension Memory.Inline {

        // SAFETY: a _Raw is ~Copyable and has one owner; the compiler takes no checked Sendable on a raw layout.
        @_rawLayout(likeArrayOf: UInt8, count: n)
        @usableFromInline
        package struct _Raw: ~Copyable, @unchecked Sendable {
            @inlinable package init() {}
        }
    }
#endif
