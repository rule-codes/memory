#if Lock
    extension Memory.Lock {

        @frozen public enum Kind: Sendable, Equatable, Hashable {

            case shared

            case exclusive
        }
    }
#endif
