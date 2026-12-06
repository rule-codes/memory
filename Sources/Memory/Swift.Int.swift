extension Swift::Int {

    @inlinable
    public init(_ size: Memory.Page.Size) {
        self = Int(bitPattern: size)
    }
}

extension Swift::Int {

    @inlinable
    public init(_ capacity: Memory.Capacity) {
        self = Int(bitPattern: capacity)
    }
}
