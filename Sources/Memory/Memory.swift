public import Cardinal
public import Ordinal
public import Tagged

@frozen public enum Memory {}

extension Memory {

    public typealias Capacity = Tagged<Memory, Cardinal>

    public typealias Address = Tagged<Memory, Ordinal>
}
