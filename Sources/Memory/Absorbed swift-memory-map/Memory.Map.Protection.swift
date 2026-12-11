#if Map
    extension Memory.Map {

        @frozen public struct Protection: Sendable, Equatable, Hashable, ExpressibleByArrayLiteral {

            public let rawValue: Int32

            @inlinable
            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }

            @inlinable
            public init(arrayLiteral elements: Self...) {
                self = elements.reduce(Self(rawValue: 0)) { $0 | $1 }
            }
        }
    }

    extension Memory.Map.Protection {
        public static let none = Self(rawValue: 0)

        @inlinable
        public static func | (lhs: Self, rhs: Self) -> Self {
            Self(rawValue: lhs.rawValue | rhs.rawValue)
        }

        @inlinable
        public func contains(_ other: Self) -> Bool {
            (rawValue & other.rawValue) == other.rawValue
        }
    }
#endif
