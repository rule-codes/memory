extension Swift::UnsafeRawPointer {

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
