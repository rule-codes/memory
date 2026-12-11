#if Map
    extension Memory.Map.Access {

        @frozen public struct Allows: Sendable {
            @usableFromInline
            let access: Memory.Map.Access

            @inlinable
            package init(access: Memory.Map.Access) {
                self.access = access
            }
        }
    }

    extension Memory.Map.Access.Allows {
        @inlinable
        public var read: Bool { access.contains(.read) }

        @inlinable
        public var write: Bool { access.contains(.write) }
    }
#endif
