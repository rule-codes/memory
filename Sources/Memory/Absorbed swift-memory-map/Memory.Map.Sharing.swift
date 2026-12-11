#if Map
    extension Memory.Map {

        @frozen public enum Sharing: Sendable, Equatable {

            case shared

            case `private`
        }
    }
#endif
