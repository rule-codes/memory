extension Memory {

    public struct Alignment: Sendable, Equatable, Hashable {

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

        self.shift = Memory.Shift(unchecked: UInt8(value.trailingZeroBitCount))
    }

    @_disfavoredOverload
    @available(*, deprecated, message: "rewrite: .init(Cardinal(UInt(clamping: $0)))")
    public init(
        _ magnitude: Int
    ) throws(Self.Error) {
        guard magnitude > 0 else { throw .notPowerOfTwo(magnitude) }
        try self.init(Cardinal(UInt(magnitude)))
    }
}

extension Memory.Alignment {

    @usableFromInline
    internal init(uncheckedShift: UInt8) {
        self.shift = Memory.Shift(unchecked: uncheckedShift)
    }
}

extension Memory.Alignment {

    public static let byte = Memory.Alignment(uncheckedShift: 0)

    public static let `1` = Memory.Alignment(uncheckedShift: 0)

    public static let `2` = Memory.Alignment(uncheckedShift: 1)

    public static let word = Memory.Alignment(uncheckedShift: 2)

    public static let `4` = Memory.Alignment(uncheckedShift: 2)

    public static let `8` = Memory.Alignment(uncheckedShift: 3)

    public static let `16` = Memory.Alignment(uncheckedShift: 4)

    public static let `512` = Memory.Alignment(uncheckedShift: 9)

    public static let `1024` = Memory.Alignment(uncheckedShift: 10)

    public static let `4096` = Memory.Alignment(uncheckedShift: 12)

    public static let `8192` = Memory.Alignment(uncheckedShift: 13)

    public static let `16384` = Memory.Alignment(uncheckedShift: 14)
}

extension Memory.Alignment {

    public func magnitude<Carrier: FixedWidthInteger>(
        as _: Carrier.Type = Carrier.self
    ) -> Carrier {
        shift.magnitude(as: Carrier.self)
    }

    public func mask<Carrier: FixedWidthInteger>(
        as _: Carrier.Type = Carrier.self
    ) -> Carrier {
        shift.mask(as: Carrier.self)
    }

    public func validated<Carrier: FixedWidthInteger>(
        for _: Carrier.Type
    ) throws(Self.Error) -> Self {

        let shiftCount = Int(bitPattern: shift.bits)
        guard shiftCount < Carrier.bitWidth else {

            throw .shiftExceedsBitWidth(shift: UInt8(shiftCount), bitWidth: Carrier.bitWidth)
        }
        return self
    }
}

extension Memory.Alignment {

    public func isAligned(_ pointer: UnsafeRawPointer) -> Bool {
        UInt(bitPattern: pointer) & shift.mask() == 0
    }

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

    @available(*, deprecated, renamed: "align(up:)")
    @inlinable
    public func alignUp<Scalar: FixedWidthInteger>(_ value: Scalar) -> Scalar {
        align(up: value)
    }

    @inlinable
    public func align<Scalar: FixedWidthInteger>(
        upReportingOverflow value: Scalar
    ) -> (partialValue: Scalar, overflow: Bool) {
        let mask: Scalar = shift.mask()
        let addition = value.addingReportingOverflow(mask)
        return (addition.partialValue & ~mask, addition.overflow)
    }

    @available(*, deprecated, renamed: "align(upReportingOverflow:)")
    @inlinable
    public func alignUpReportingOverflow<Scalar: FixedWidthInteger>(
        _ value: Scalar
    ) -> (partialValue: Scalar, overflow: Bool) {
        align(upReportingOverflow: value)
    }

    @inlinable
    public func align<Scalar: FixedWidthInteger>(down value: Scalar) -> Scalar {
        let mask: Scalar = shift.mask()
        return value & ~mask
    }

    @available(*, deprecated, renamed: "align(down:)")
    @inlinable
    public func alignDown<Scalar: FixedWidthInteger>(_ value: Scalar) -> Scalar {
        align(down: value)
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
        @available(*, deprecated, renamed: "align(up:)")
        @inlinable
        public func alignUp<C: Carrier.`Protocol`>(_ value: C) -> C
        where C.Underlying: FixedWidthInteger {
            align(up: value)
        }

        @_disfavoredOverload
        @inlinable
        public func align<C: Carrier.`Protocol`>(down value: C) -> C
        where C.Underlying: FixedWidthInteger {
            C(align(down: value.underlying))
        }

        @_disfavoredOverload
        @available(*, deprecated, renamed: "align(down:)")
        @inlinable
        public func alignDown<C: Carrier.`Protocol`>(_ value: C) -> C
        where C.Underlying: FixedWidthInteger {
            align(down: value)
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
        "\(magnitude() as Int)"
    }
}
