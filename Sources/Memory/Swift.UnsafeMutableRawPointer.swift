extension Swift::UnsafeMutableRawPointer {

    @inlinable
    public init?(_ address: Memory.Address) {
        unsafe self.init(bitPattern: address.bitPattern)
    }

    @inlinable
    public init?<Tag: ~Copyable & ~Escapable>(_ address: Tagged<Tag, Memory.Address>) {
        unsafe self.init(address.underlying)
    }

    @inlinable
    public init(unchecked address: Memory.Address) {
        guard let pointer = unsafe Self(address) else {
            preconditionFailure("the null address has no pointer representation")
        }
        unsafe self = pointer
    }
}

extension Swift::UnsafeMutableRawPointer {

    @inlinable
    package static func allocate(
        bytes: Memory.Address.Count,
        alignment: Memory.Alignment
    ) -> Self? {
        guard let count = Int(exactly: bytes.underlying),
            let boundary = Int(exactly: UInt(1) << alignment.shift.bits), boundary > 0
        else { return nil }
        return allocate(byteCount: count, alignment: boundary)
    }
}
