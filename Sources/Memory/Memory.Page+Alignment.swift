public import Tagged

extension Memory.Alignment {

    @_disfavoredOverload
    @inlinable
    public init(_ pageSize: Memory.Page.Size) {

        do {
            self = try Memory.Alignment(pageSize.underlying)
        } catch {
            preconditionFailure("a page size is a valid alignment: \(error)")
        }
    }
}

extension Memory.Page.Size {

    @inlinable
    public var alignment: Memory.Alignment {
        Memory.Alignment(self)
    }
}
