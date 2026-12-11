public import Tagged

extension Memory.Address {

    // UNFROZEN: the ways an address can be refused may grow.
    public enum Error: Swift::Error, Equatable, Hashable, Sendable {

        case null

        case fault
    }
}
