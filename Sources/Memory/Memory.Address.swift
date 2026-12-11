import Cardinal
public import Ordinal
public import Tagged

extension Memory.Address {

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: Memory.Address is the typed form of a machine address; converting it from and to the standard library's pointers is what it is for.
    public init(_ pointer: UnsafeRawPointer) {
        self.init(_unchecked: Ordinal(UInt(bitPattern: pointer)))
    }

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: Memory.Address is the typed form of a machine address; converting it from and to the standard library's pointers is what it is for.
    public init<T: ~Copyable>(_ pointer: UnsafePointer<T>) {
        unsafe self.init(UnsafeRawPointer(pointer))
    }

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: Memory.Address is the typed form of a machine address; converting it from and to the standard library's pointers is what it is for.
    public init<T: ~Copyable>(_ pointer: UnsafeMutablePointer<T>) {
        unsafe self.init(UnsafeRawPointer(pointer))
    }

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: Memory.Address is the typed form of a machine address; converting it from and to the standard library's pointers is what it is for.
    public init(_ pointer: UnsafeMutableRawPointer) {
        unsafe self.init(UnsafeRawPointer(pointer))
    }
}

extension Memory.Address {

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: Memory.Address is the typed form of a machine address; converting it from and to the standard library's pointers is what it is for.
    public init(_ pointer: UnsafeRawPointer?) throws(Self.Error) {
        guard let pointer = unsafe pointer else { throw .null }
        unsafe self.init(pointer)
    }

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: Memory.Address is the typed form of a machine address; converting it from and to the standard library's pointers is what it is for.
    public init<T: ~Copyable>(_ pointer: UnsafePointer<T>?) throws(Self.Error) {
        guard let pointer = unsafe pointer else { throw .null }
        unsafe self.init(pointer)
    }

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: Memory.Address is the typed form of a machine address; converting it from and to the standard library's pointers is what it is for.
    public init<T: ~Copyable>(_ pointer: UnsafeMutablePointer<T>?) throws(Self.Error) {
        guard let pointer = unsafe pointer else { throw .null }
        unsafe self.init(pointer)
    }

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: Memory.Address is the typed form of a machine address; converting it from and to the standard library's pointers is what it is for.
    public init(_ pointer: UnsafeMutableRawPointer?) throws(Self.Error) {
        guard let pointer = unsafe pointer else { throw .null }
        unsafe self.init(pointer)
    }
}

extension Memory.Address {

    @inlinable
    public var bitPattern: UInt { UInt(bitPattern: Int(bitPattern: self)) }
}

extension Memory.Address {

    @unsafe
    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: Memory.Address is the typed form of a machine address; converting it from and to the standard library's pointers is what it is for.
    public var pointer: UnsafeRawPointer {
        guard let pointer = unsafe UnsafeRawPointer(bitPattern: bitPattern) else {
            preconditionFailure("the null address has no pointer representation")
        }
        return unsafe pointer
    }
}
