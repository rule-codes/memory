public import Bit
public import Cardinal
public import Index
public import Tagged

extension Memory {

    @frozen public struct Shift: Sendable {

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
    package init(unchecked value: UInt8) {
        assert(value <= Self.limit, "Shift value out of range")
        self.rawValue = Tagged(_unchecked: Cardinal(UInt(value)))
    }
}

extension Memory.Shift {

    public static let zero = Memory.Shift(unchecked: 0)

    public static let one = Memory.Shift(unchecked: 1)

    public static let two = Memory.Shift(unchecked: 2)

    public static let three = Memory.Shift(unchecked: 3)

    public static let four = Memory.Shift(unchecked: 4)

    public static let nine = Memory.Shift(unchecked: 9)

    public static let kilo = Memory.Shift(unchecked: 10)

    public static let twelve = Memory.Shift(unchecked: 12)

    public static let `8k` = Memory.Shift(unchecked: 13)

    public static let fourteen = Memory.Shift(unchecked: 14)
}

extension Memory.Shift {

    @inlinable
    public func magnitude<Carrier: FixedWidthInteger>(
        as _: Carrier.Type = Carrier.self
    ) -> Carrier {
        do throws(Self.Error) {
            _ = try validated(for: Carrier.self)
        } catch {
            preconditionFailure(
                "Memory.Shift \(bits) exceeds \(Carrier.bitWidth)-bit carrier width"
            )
        }
        return Carrier(1) << Int(bitPattern: bits)
    }

    @inlinable
    public func mask<Carrier: FixedWidthInteger>(
        as _: Carrier.Type = Carrier.self
    ) -> Carrier {
        do throws(Self.Error) {
            _ = try validated(for: Carrier.self)
        } catch {
            preconditionFailure(
                "Memory.Shift \(bits) exceeds \(Carrier.bitWidth)-bit carrier width"
            )
        }
        return (Carrier(1) << Int(bitPattern: bits)) &- 1
    }

    @inlinable
    public func validated<Carrier: FixedWidthInteger>(
        for _: Carrier.Type
    ) throws(Self.Error) -> Self {
        let count = Int(bitPattern: bits)
        guard count < Carrier.bitWidth else {
            throw .outOfRange(value: count, maximum: UInt8(Carrier.bitWidth - 1))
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
