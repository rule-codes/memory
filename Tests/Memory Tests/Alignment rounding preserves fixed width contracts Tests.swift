import Memory
import Standard_Library_Extensions_Test_Support
import Testing

enum `Alignment rounding preserves fixed width contracts Tests` {}

extension `Alignment rounding preserves fixed width contracts Tests` {
    @Suite(.hang)
    struct `Alignment rounding preserves fixed width contracts` {
        @Test(arguments: Array(0..<8))
        func `every narrow signed and unsigned value follows mathematical rounding`(exponent: Int) throws {
            let magnitude = 1 << exponent
            let alignment = try Memory.Alignment(Cardinal(UInt(clamping: magnitude)))
            for value in (Int(Int8.min)...Int(Int8.max)) {
                verify(Int8(value), alignment: alignment, magnitude: magnitude)
            }
            for value in (Int(UInt8.min)...Int(UInt8.max)) {
                verify(UInt8(value), alignment: alignment, magnitude: magnitude)
            }
        }

        @Test(arguments: Array(0...(Int.bitWidth - 2)))
        func `wider boundaries report exactly the unrepresentable rounded values`(exponent: Int) throws {
            let magnitude = 1 << exponent
            let alignment = try Memory.Alignment(Cardinal(UInt(clamping: magnitude)))
            if exponent < 16 {
                verifyBoundaries(Int16.self, alignment: alignment, magnitude: magnitude)
                verifyBoundaries(UInt16.self, alignment: alignment, magnitude: magnitude)
            }
            if exponent < 32 {
                verifyBoundaries(Int32.self, alignment: alignment, magnitude: magnitude)
                verifyBoundaries(UInt32.self, alignment: alignment, magnitude: magnitude)
            }
            verifyBoundaries(Int64.self, alignment: alignment, magnitude: magnitude)
            verifyBoundaries(UInt64.self, alignment: alignment, magnitude: magnitude)
        }

        @Test
        func `signed sign bit alignments retain their magnitude and mask semantics`() throws {
            let alignment = try Memory.Alignment(128)
            _ = try alignment.validated(for: Int8.self)
            #expect(try alignment.magnitude(as: Int8.self) == Int8.min)
            #expect(alignment.mask(as: Int8.self) == Int8.max)

            let negative = alignment.align(upReportingOverflow: Int8(-1))
            #expect(negative.partialValue == 0)
            #expect(!negative.overflow)
            let positive = alignment.align(upReportingOverflow: Int8(1))
            #expect(positive.partialValue == Int8.min)
            #expect(positive.overflow)
            #expect(alignment.align(up: Int8(1)) == Int8.min)
        }

        @Test(arguments: [8, 16, 32, 62])
        func `an alignment wider than the type rounds every value but zero out of its range`(exponent: Int) throws {
            let alignment = try Memory.Alignment(Cardinal(UInt(1) << exponent))
            for value in Int8.min...Int8.max { verifyBeyondWidth(value, alignment: alignment) }
            for value in UInt8.min...UInt8.max { verifyBeyondWidth(value, alignment: alignment) }
        }
    }
}

private func verifyBeyondWidth<Value: FixedWidthInteger>(_ value: Value, alignment: Memory.Alignment) {
    let result = alignment.align(upReportingOverflow: value)
    #expect(result.partialValue == 0)
    #expect(result.overflow == (value > 0))
    #expect(alignment.align(up: value) == 0)
    #expect(alignment.align(down: value) == 0)
    #expect(alignment.isAligned(value) == (value == 0))
}

private func verify<Value: FixedWidthInteger>(
    _ value: Value,
    alignment: Memory.Alignment,
    magnitude: Int
) {
    let wide = Int128(value)
    let modulus = Int128(magnitude)
    let remainder = (wide % modulus + modulus) % modulus
    let upper = wide + (modulus - remainder) % modulus
    let lower = wide - remainder
    let result = alignment.align(upReportingOverflow: value)

    #expect(result.partialValue == Value(truncatingIfNeeded: upper))
    #expect(result.overflow == (upper > Int128(Value.max)))
    #expect(alignment.align(up: value) == result.partialValue)
    #expect(alignment.align(down: value) == Value(lower))
    #expect(alignment.isAligned(value) == (remainder == 0))
    #expect(alignment.isAligned(result.partialValue))
}

private func verifyBoundaries<Value: FixedWidthInteger>(
    _: Value.Type,
    alignment: Memory.Alignment,
    magnitude: Int
) {
    let minimum = Int128(Value.min)
    let maximum = Int128(Value.max)
    let modulus = Int128(magnitude)
    let lastAligned = maximum - maximum % modulus
    let candidates: Set<Int128> = [
        minimum, minimum + 1, -modulus, -modulus + 1, -1, 0, 1,
        modulus - 1, modulus, modulus + 1,
        lastAligned - 1, lastAligned, lastAligned + 1, maximum,
    ]
    for wide in candidates.sorted() where minimum <= wide && wide <= maximum {
        verify(Value(wide), alignment: alignment, magnitude: magnitude)
    }
}
