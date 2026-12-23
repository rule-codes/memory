#if Map
    extension Memory.Map {

        @frozen public enum Sharing: Equatable {

            case shared

            case `private`
        }
    }
#endif
