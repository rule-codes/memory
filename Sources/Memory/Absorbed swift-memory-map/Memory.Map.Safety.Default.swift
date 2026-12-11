#if Map
    extension Memory.Map.Safety {

        @frozen public enum Default {}
    }

    extension Memory.Map.Safety.Default {
        public static var read: Memory.Map.Safety {
            .coordinated(.shared, scope: .mapped)
        }

        public static var write: Memory.Map.Safety {
            .coordinated(.exclusive, scope: .mapped)
        }
    }
#endif
