#if Map
    extension Memory.Map.Safety {

        public enum Scope: Sendable, Equatable {

            case file

            case mapped
        }
    }
#endif
