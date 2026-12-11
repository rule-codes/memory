#if Carrier
    public import Cardinal
    public import Carrier
    public import Property

    extension Memory.Alignment {

        @frozen public enum Align {}
    }

    extension Memory.Alignment {

        @inlinable
        public var align: Property<Align, Memory.Alignment> {
            .init(self)
        }
    }

    extension Property where Tag == Memory.Alignment.Align, Base == Memory.Alignment {

        @inlinable
        public func up<C: Carrier.`Protocol`<Cardinal>>(_ value: C) -> C {
            let mask: UInt = base.shift.mask()
            return C(Cardinal((UInt(bitPattern: Int(bitPattern: value)) &+ mask) & ~mask))
        }

        @inlinable
        public func down<C: Carrier.`Protocol`<Cardinal>>(_ value: C) -> C {
            C(Cardinal(UInt(bitPattern: Int(bitPattern: value)) & ~base.shift.mask()))
        }
    }
#endif
