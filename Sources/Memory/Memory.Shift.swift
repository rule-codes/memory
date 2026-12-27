public import Bit
public import Cardinal
public import Index
public import Tagged

extension Memory {

    @frozen public struct Shift {

        public let rawValue: Tagged<Bit, Cardinal>
    }
}

extension Memory.Shift {

    @inlinable
    public var bits: UInt { UInt(bitPattern: Int(bitPattern: rawValue)) }
}

extension Memory.Shift {

    public static let limit: UInt8 = 63
}

extension Memory.Shift {

    @inlinable
    public init(_ count: Index<Bit>.Count) throws(Self.Error) {
        let value = count.underlying.rawValue
        guard value <= UInt(Self.limit) else {
            throw .outOfRange(value: Int(clamping: value), maximum: Self.limit)
        }
        self.rawValue = count
    }
}

extension Memory.Shift {

    @inlinable
    package init(truncating value: UInt8) {
        self.rawValue = Tagged(_unchecked: Cardinal(UInt(value & Self.limit)))
    }
}

extension Memory.Shift {

    public static let zero = Memory.Shift(truncating: 0)

    public static let one = Memory.Shift(truncating: 1)

    public static let two = Memory.Shift(truncating: 2)

    public static let three = Memory.Shift(truncating: 3)

    public static let four = Memory.Shift(truncating: 4)

    public static let nine = Memory.Shift(truncating: 9)

    public static let kilo = Memory.Shift(truncating: 10)

    public static let twelve = Memory.Shift(truncating: 12)

    public static let `8k` = Memory.Shift(truncating: 13)

    public static let fourteen = Memory.Shift(truncating: 14)
}

extension Memory.Shift {

    @inlinable
    public func magnitude<Carrier: FixedWidthInteger>(
        as _: Carrier.Type = Carrier.self
    ) throws(Self.Error) -> Carrier {
        _ = try validated(for: Carrier.self)
        return Carrier(truncatingIfNeeded: 1) << bits
    }

    @inlinable
    public func mask<Carrier: FixedWidthInteger>(
        as _: Carrier.Type = Carrier.self
    ) -> Carrier {
        (Carrier(truncatingIfNeeded: 1) << bits) &- Carrier(truncatingIfNeeded: 1)
    }

    @inlinable
    public func validated<Carrier: FixedWidthInteger>(
        for _: Carrier.Type
    ) throws(Self.Error) -> Self {
        let count = Int(bitPattern: bits)
        guard count < Carrier.bitWidth else {
            throw .outOfRange(value: count, maximum: UInt8(clamping: Carrier.bitWidth - 1))
        }
        return self
    }
}

extension Memory.Shift: Swift::Comparable {

    @inlinable
    public static func < (lhs: Memory.Shift, rhs: Memory.Shift) -> Bool {
        lhs.bits < rhs.bits
    }
}

extension Memory.Shift: Swift::CustomStringConvertible {

    public var description: String {
        "\(bits)"
    }
}

extension Memory.Shift: Swift::Equatable, Swift::Hashable {

    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.bits == rhs.bits
    }

    @inlinable
    public func hash(into hasher: inout Hasher) {
        hasher.combine(bits)
    }
}
