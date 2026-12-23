extension Memory.Layout {

    @frozen public enum Error: Swift::Error, Equatable {

        case overflow(count: UInt, stride: Int)
    }
}
