#if Map
    extension Memory.Map {

        public enum Scope: Sendable, Equatable {

            case file

            case mapped
        }
    }
#endif
