#if Map
    extension Memory.Map {

        public enum Safety: Sendable, Equatable {

            case coordinated(Memory.Lock.Kind, scope: Memory.Map.Scope)

            case unchecked
        }
    }

    extension Memory.Map.Safety {

        /// The default safety of a read-only mapping: a shared lock on the mapped range.
        public static var read: Memory.Map.Safety {
            .coordinated(.shared, scope: .mapped)
        }

        /// The default safety of a writable mapping: an exclusive lock on the mapped range.
        public static var write: Memory.Map.Safety {
            .coordinated(.exclusive, scope: .mapped)
        }
    }
#endif
