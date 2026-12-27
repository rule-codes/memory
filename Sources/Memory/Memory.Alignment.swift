public import Tagged

extension Memory {

    @frozen public struct Alignment: Equatable, Hashable {

        public let shift: Memory.Shift
    }
}

extension Memory.Alignment {

    public init(
        _ magnitude: Cardinal
    ) throws(Self.Error) {
        let value = magnitude.rawValue
        guard value > 0, value & (value - 1) == 0 else {
            throw .notPowerOfTwo(Int(clamping: value))
        }

        self.shift = Memory.Shift(truncating: UInt8(value.trailingZeroBitCount))
    }
}

extension Memory.Alignment {

    @usableFromInline
    internal init(shift: UInt8) {
        self.shift = Memory.Shift(truncating: shift)
    }
}

extension Memory.Alignment {

    @inlinable
    public init<Value: ~Copyable & ~Escapable>(of _: Value.Type) {
        self.init(shift: UInt8(MemoryLayout<Value>.alignment.trailingZeroBitCount))
    }
}

extension Memory.Alignment {

    public static let byte = Memory.Alignment(shift: 0)

    public static let `1` = Memory.Alignment(shift: 0)

    public static let `2` = Memory.Alignment(shift: 1)

    public static let word = Memory.Alignment(shift: 2)

    public static let `4` = Memory.Alignment(shift: 2)

    public static let `8` = Memory.Alignment(shift: 3)

    public static let `16` = Memory.Alignment(shift: 4)

    public static let `512` = Memory.Alignment(shift: 9)

    public static let `1024` = Memory.Alignment(shift: 10)

    public static let `4096` = Memory.Alignment(shift: 12)

    public static let `8192` = Memory.Alignment(shift: 13)

    public static let `16384` = Memory.Alignment(shift: 14)
}

extension Memory.Alignment {

    public func magnitude<Carrier: FixedWidthInteger>(
        as _: Carrier.Type = Carrier.self
    ) throws(Self.Error) -> Carrier {
        do throws(Memory.Shift.Error) {
            return try shift.magnitude(as: Carrier.self)
        } catch {
            throw .shiftExceedsBitWidth(shift: UInt8(clamping: shift.bits), bitWidth: Carrier.bitWidth)
        }
    }

    public func mask<Carrier: FixedWidthInteger>(
        as _: Carrier.Type = Carrier.self
    ) -> Carrier {
        shift.mask(as: Carrier.self)
    }

    public func validated<Carrier: FixedWidthInteger>(
        for _: Carrier.Type
    ) throws(Self.Error) -> Self {
        guard shift.bits < Carrier.bitWidth else {
            throw .shiftExceedsBitWidth(shift: UInt8(clamping: shift.bits), bitWidth: Carrier.bitWidth)
        }
        return self
    }
}

extension Memory.Alignment {

    @unsafe
    public func isAligned(_ pointer: UnsafeRawPointer) -> Bool {
        UInt(bitPattern: pointer) & shift.mask() == 0
    }

    @unsafe
    public func isAligned(_ pointer: UnsafeMutableRawPointer) -> Bool {
        UInt(bitPattern: pointer) & shift.mask() == 0
    }
}

extension Memory.Alignment {

    @inlinable
    public func isAligned<Scalar: FixedWidthInteger>(_ value: Scalar) -> Bool {
        value & shift.mask() == 0
    }

    @inlinable
    public func align<Scalar: FixedWidthInteger>(up value: Scalar) -> Scalar {
        align(upReportingOverflow: value).partialValue
    }

    @inlinable
    public func align<Scalar: FixedWidthInteger>(
        upReportingOverflow value: Scalar
    ) -> (partialValue: Scalar, overflow: Bool) {
        guard shift.bits < Scalar.bitWidth else { return (0, value > 0) }
        let mask: Scalar = shift.mask()
        let addition = value.addingReportingOverflow(mask)
        return (addition.partialValue & ~mask, addition.overflow)
    }

    @inlinable
    public func align<Scalar: FixedWidthInteger>(down value: Scalar) -> Scalar {
        let mask: Scalar = shift.mask()
        return value & ~mask
    }
}

#if Carrier
    public import Carrier
    extension Memory.Alignment {

        @_disfavoredOverload
        @inlinable
        public func isAligned<C: Carrier.`Protocol`>(_ value: C) -> Bool
        where C.Underlying: FixedWidthInteger {
            isAligned(value.underlying)
        }

        @_disfavoredOverload
        @inlinable
        public func align<C: Carrier.`Protocol`>(up value: C) -> C
        where C.Underlying: FixedWidthInteger {
            C(align(up: value.underlying))
        }

        @_disfavoredOverload
        @inlinable
        public func align<C: Carrier.`Protocol`>(down value: C) -> C
        where C.Underlying: FixedWidthInteger {
            C(align(down: value.underlying))
        }
    }
#endif

extension Memory.Alignment: Swift::Comparable {

    public static func < (lhs: Memory.Alignment, rhs: Memory.Alignment) -> Bool {
        lhs.shift < rhs.shift
    }
}

extension Memory.Alignment: Swift::CustomStringConvertible {

    public var description: String {
        "\(UInt64(1) << shift.bits)"
    }
}

extension Memory.Alignment {

    @_disfavoredOverload
    @inlinable
    public init(_ pageSize: Memory.Page.Size) throws(Self.Error) {
        self = try Memory.Alignment(pageSize.underlying)
    }
}
