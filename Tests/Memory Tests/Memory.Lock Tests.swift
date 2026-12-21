#if Lock
    import Testing

    @testable import Memory
    extension Memory.Lock {
        @Suite struct Test {
            @Test func `namespace is available`() {

                #expect(Bool(true))
            }

            @Test func `error description names the call and its code`() {
                #expect(Memory.Lock.Error.lock(.posix(1)).description == "mlock failed: posix(1)")
                #expect(Memory.Lock.Error.unlockAll(.win32(5)).description == "munlockall failed: win32(5)")
            }
        }
    }
#endif
