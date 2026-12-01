#if Foreign
    public import Memory

    extension Memory.Foreign {

        public static func fixture(byteCount: Int, alignment: Int = 16, census: Census) -> Memory.Foreign {
            let raw = UnsafeMutableRawBufferPointer.allocate(byteCount: byteCount, alignment: alignment)
            return unsafe Memory.Foreign(adopting: raw) { region in
                unsafe region.deallocate()
                census.record()
            }
        }
    }
#endif
