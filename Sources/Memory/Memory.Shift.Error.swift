extension Memory.Shift {

    @frozen public enum Error: Swift::Error, Sendable, Equatable {

        case outOfRange(value: Int, maximum: UInt8)
    }
}

extension Memory.Shift.Error: Swift::CustomStringConvertible {

    public var description: String {
        switch self {
        case .outOfRange(let value, let maximum):
            var text = String()
            text.reserveCapacity(64)
            text += "shift out of range (was "
            text += value.description
            text += ", valid: 0..."
            text += maximum.description
            text += ")"
            return text
        }
    }
}
