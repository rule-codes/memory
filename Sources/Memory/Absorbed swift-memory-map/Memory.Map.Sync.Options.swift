#if Map
    extension Memory.Map.Sync {

        /// How a sync of a mapping waits, and whether it invalidates other mappings of the file.
        public struct Options: Sendable, Equatable, Hashable {
            public let rawValue: Int32

            @inlinable
            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Memory.Map.Sync.Options {

        @inlinable
        public static func | (lhs: Self, rhs: Self) -> Self {
            Self(rawValue: lhs.rawValue | rhs.rawValue)
        }
    }
#endif
