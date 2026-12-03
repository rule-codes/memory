#if Shared
    extension Memory.Shared {

        /// How opening a shared memory object treats one that exists or does not: each platform maps these to its own
        /// flags.
        public struct Options: OptionSet, Sendable, Hashable {

            public let rawValue: UInt8

            @inlinable
            public init(rawValue: UInt8) {
                self.rawValue = rawValue
            }
        }
    }

    extension Memory.Shared.Options {

        /// Create the object when it does not exist.
        public static let create = Self(rawValue: 1 << 0)

        /// With `create`, fail when the object exists.
        public static let exclusive = Self(rawValue: 1 << 1)

        /// Cut an existing object to length zero.
        public static let truncate = Self(rawValue: 1 << 2)
    }
#endif
