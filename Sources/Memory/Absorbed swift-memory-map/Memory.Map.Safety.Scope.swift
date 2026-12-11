#if Map
    extension Memory.Map.Safety {

        @frozen public enum Scope: Sendable, Equatable {

            case file

            case mapped
        }
    }
#endif
