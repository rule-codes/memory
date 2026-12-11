#if Map
    extension Memory.Map {

        // UNFROZEN: a list of safety policies for a mapping that may grow.
        public enum Safety: Sendable, Equatable {

            case coordinated(Memory.Lock.Kind, scope: Scope)

            case unchecked
        }
    }

    extension Memory.Map.Safety {

        public static var `default`: Default.Type { Default.self }
    }
#endif
