#if Lock
    public import Error
    extension Memory.Lock {

        // UNFROZEN: the failures of locking follow the system calls it wraps and will grow.
        public enum Error: Swift::Error, Sendable, Equatable {

            case lock(Error::Error.Code)

            case unlock(Error::Error.Code)

            case lockAll(Error::Error.Code)

            case unlockAll(Error::Error.Code)
        }
    }

    extension Memory.Lock.Error: CustomStringConvertible {

        public var description: Swift::String {
            let call: Swift::String
            let code: Error::Error.Code
            switch self {
            case .lock(let failure):
                (call, code) = ("mlock", failure)

            case .unlock(let failure):
                (call, code) = ("munlock", failure)

            case .lockAll(let failure):
                (call, code) = ("mlockall", failure)

            case .unlockAll(let failure):
                (call, code) = ("munlockall", failure)
            }
            var text = Swift::String()
            text.reserveCapacity(48)
            text.append(call)
            text.append(" failed: ")
            text.append(code.description)
            return text
        }
    }
#endif
