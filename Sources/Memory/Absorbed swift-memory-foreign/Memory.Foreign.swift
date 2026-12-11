#if Foreign

    extension Memory {

        @frozen
        @safe
        public struct Foreign: ~Copyable {

            @usableFromInline
            internal let _region: UnsafeMutableRawBufferPointer

            @usableFromInline
            internal var _finalizer: ((UnsafeMutableRawBufferPointer) -> Void)?

            @unsafe @inlinable
            // swift-linter:disable:next unsafe pointer in public signature
            // REASON: Memory.Foreign holds memory that foreign code allocated; its pointer and its release are what it carries.
            public init(
                adopting region: UnsafeMutableRawBufferPointer,
                finalizer: @escaping (UnsafeMutableRawBufferPointer) -> Void
            ) {
                unsafe precondition(region.baseAddress != nil && !region.isEmpty, "Memory.Foreign cannot adopt an empty region")
                unsafe self._region = region
                unsafe self._finalizer = finalizer
            }

            deinit {
                if let finalizer = unsafe _finalizer { unsafe finalizer(_region) }
            }
        }
    }

    extension Memory.Foreign {

        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: Memory.Foreign holds memory that foreign code allocated; its pointer and its release are what it carries.
        public consuming func take() -> (
            region: UnsafeMutableRawBufferPointer,
            finalizer: (UnsafeMutableRawBufferPointer) -> Void
        ) {

            guard let finalizer = unsafe _finalizer else {
                preconditionFailure("a foreign memory region's finalizer is taken exactly once")
            }
            unsafe _finalizer = nil
            return unsafe (_region, finalizer)
        }
    }
#endif
