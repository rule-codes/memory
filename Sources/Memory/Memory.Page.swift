public import Cardinal
public import Tagged

extension Memory {

    @frozen public enum Page {}
}

extension Memory.Page {

    public typealias Size = Tagged<Memory.Page, Cardinal>
}
