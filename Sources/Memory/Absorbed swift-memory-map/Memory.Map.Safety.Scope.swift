#if Map
    extension Memory.Map.Safety {

        // UNFROZEN: a list of scopes a coordinated mapping can lock that may grow.
        public enum Scope: Sendable, Equatable {

            case file

            case mapped
        }
    }
#endif
