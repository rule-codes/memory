#if Lock
    import Testing

    @testable import Memory
    extension Memory.Lock {
        @Suite struct Test {
            @Test func `namespace is available`() {

                #expect(Bool(true))
            }
        }
    }
#endif
