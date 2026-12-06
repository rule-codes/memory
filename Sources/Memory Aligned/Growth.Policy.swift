#if Growth
    public import Cardinal
    public import Growth
    public import Memory

    extension Growth.Policy where Element: ~Copyable {

        @inlinable
        public static func paged(_ alignment: Memory.Alignment) -> Self {
            .custom { current throws(Error) in
                let minimum = current == .zero ? Count.one : current
                let value = UInt(bitPattern: Int(bitPattern: minimum))
                let rounded = alignment.align(up: value)
                guard rounded >= value else { throw .overflow }
                return Count(Cardinal(rounded))
            }
        }
    }
#endif
