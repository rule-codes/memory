public import Tagged

extension Memory.Page.Size {

    @inlinable
    public var alignment: Memory.Alignment {
        get throws(Memory.Alignment.Error) {
            try Memory.Alignment(self)
        }
    }
}
