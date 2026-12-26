extension Memory.Layout {

    @frozen public enum Error: Swift::Error, Hashable {

        case overflow(count: UInt, stride: Int)
    }
}
