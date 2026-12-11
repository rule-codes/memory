#if Growth
    public import Byte
    public import Growth

    extension Memory.Aligned {

        // UNFROZEN: the failures of an aligned buffer may grow.
        public enum Error: Swift.Error, Sendable, Equatable {

            case allocationFailed

            case growth(Growth.Policy<Byte>.Error)
        }
    }
#endif
