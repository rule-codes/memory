#if Map
    extension Memory.Map {

        @frozen public struct Access: OptionSet, Sendable, Hashable {

            public let rawValue: Int

            @inlinable
            public init(rawValue: Int) {
                self.rawValue = rawValue
            }
        }
    }

    extension Memory.Map.Access {

        public static let read = Self(rawValue: 1 << 0)

        public static let write = Self(rawValue: 1 << 1)
    }

    extension Memory.Map.Access {

        public var allows: Allows { Allows(access: self) }
    }
#endif
