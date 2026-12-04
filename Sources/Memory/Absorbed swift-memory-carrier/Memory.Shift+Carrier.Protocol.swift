#if Carrier
    public import Cardinal
    public import Carrier
    public import Index
    public import Bit
    public import Tagged

    extension Memory.Shift: Carrier.`Protocol` {

        public typealias Underlying = Cardinal

        public typealias Domain = Never

        @inlinable
        public var underlying: Cardinal {
            rawValue.underlying
        }

        @_disfavoredOverload
        @inlinable
        public init(_ underlying: Cardinal) {
            precondition(
                underlying.rawValue <= UInt(Self.limit),
                "Memory.Shift carrier value exceeds the supported shift range"
            )
            do {
                self = try Self(Index<Bit>.Count(underlying.rawValue))
            } catch {
                preconditionFailure("Memory.Shift rejected a prevalidated carrier value")
            }
        }
    }
#endif
