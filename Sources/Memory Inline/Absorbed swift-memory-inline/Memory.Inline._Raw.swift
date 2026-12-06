#if MemoryInline
    public import Memory

    extension Memory.Inline {

        @_rawLayout(likeArrayOf: UInt8, count: n)
        @usableFromInline
        package struct _Raw: ~Copyable {
            @inlinable package init() {}
        }
    }
#endif
