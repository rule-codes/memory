#if Foreign
    public import Memory

    extension Memory.Foreign {

        public static func fixture(
            byteCount: Memory.Address.Count,
            alignment: Memory.Alignment = .`16`,
            census: Census
        ) -> Memory.Foreign {
            let raw = UnsafeMutableRawBufferPointer.allocate(
                byteCount: Int(clamping: byteCount),
                alignment: alignment.magnitude()
            )
            return unsafe Memory.Foreign(adopting: raw) { region in
                unsafe region.deallocate()
                census.record()
            }
        }
    }
#endif
