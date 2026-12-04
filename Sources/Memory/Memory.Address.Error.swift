public import Tagged

extension Memory.Address {

    public enum Error: Swift::Error, Equatable, Hashable, Sendable {

        case null

        case fault
    }
}
