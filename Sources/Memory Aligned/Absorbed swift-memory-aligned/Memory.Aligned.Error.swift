#if Growth
    public import Byte
    public import Growth

    extension Memory.Aligned {

        @frozen public enum Error: Swift.Error, Sendable, Equatable {

            case allocationFailed

            case growth(Growth.Policy<Byte>.Error)
        }
    }
#endif
