extension Memory.Alignment {

    @frozen public enum Error: Swift::Error, Sendable, Equatable {

        case notPowerOfTwo(Int)

        case shiftExceedsBitWidth(shift: UInt8, bitWidth: Int)
    }
}

extension Memory.Alignment.Error: Swift::CustomStringConvertible {

    public var description: String {
        switch self {
        case .notPowerOfTwo(let value):
            var text = String()
            text.reserveCapacity(64)
            text += "alignment must be a power of 2 (was "
            text += value.description
            text += ")"
            return text

        case .shiftExceedsBitWidth(let shift, let bitWidth):
            var text = String()
            text.reserveCapacity(64)
            text += "shift "
            text += shift.description
            text += " exceeds carrier bit width "
            text += bitWidth.description
            return text
        }
    }
}
