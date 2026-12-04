extension Memory.Shift {

    public enum Error: Swift::Error, Sendable, Equatable {

        case outOfRange(value: Int, maximum: UInt8)
    }
}

extension Memory.Shift.Error {

    @available(*, deprecated, renamed: "outOfRange(value:maximum:)")
    public static func outOfRange(value: Int, max: UInt8) -> Self {
        .outOfRange(value: value, maximum: max)
    }
}

extension Memory.Shift.Error: Swift::CustomStringConvertible {

    public var description: String {
        switch self {
        case .outOfRange(let value, let maximum):
            return "shift out of range (was \(value), valid: 0...\(maximum))"
        }
    }
}
