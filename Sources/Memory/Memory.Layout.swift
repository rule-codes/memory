public import Index
public import Tagged

extension Memory {

    @frozen public struct Layout: Equatable, Hashable {

        public let size: Memory.Address.Count

        public let alignment: Memory.Alignment

        public let offset: Memory.Address.Count
    }
}

extension Memory.Layout {

    @inlinable
    public init<Header: ~Copyable & ~Escapable, Element: ~Copyable & ~Escapable>(
        header _: Header.Type,
        element _: Element.Type,
        count: Index<Element>.Count
    ) throws(Self.Error) {
        let element = Memory.Alignment(of: Element.self)
        let offset = element.align(up: UInt(MemoryLayout<Header>.size))
        let number = count.underlying.rawValue
        let stride = MemoryLayout<Element>.stride
        let elements = number.multipliedReportingOverflow(by: UInt(stride))
        let size = offset.addingReportingOverflow(elements.partialValue)
        guard !elements.overflow, !size.overflow, size.partialValue <= UInt(Int.max) else {
            throw .overflow(count: number, stride: stride)
        }
        self.size = Memory.Address.Count(size.partialValue)
        self.alignment = max(Memory.Alignment(of: Header.self), element)
        self.offset = Memory.Address.Count(offset)
    }
}
