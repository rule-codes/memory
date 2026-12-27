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
                #expect(Memory.Lock.Error.unlock(.posix(12)).description == "munlock failed: posix(12)")
                #expect(Memory.Lock.Error.lockAll(.posix(22)).description == "mlockall failed: posix(22)")
                #expect(Memory.Lock.Error.unlockAll(.win32(5)).description == "munlockall failed: win32(5)")
            }
        }
    }

    extension Memory.Lock.Test {
        @Test func `a token releases once, by hand or when it goes`() {
            var released = 0
            do {
                var token = Memory.Lock.Token { released += 1 }
                token.release()
                token.release()
                #expect(released == 1)
            }
            #expect(released == 1)
            do { _ = Memory.Lock.Token { released += 1 } }
            #expect(released == 2)
        }

        @Test func `options hold the options they are made of`() {
            let (current, future) = (Memory.Lock.All.Options(rawValue: 1), Memory.Lock.All.Options(rawValue: 2))
            let both = current | future
            #expect(both.rawValue == 3)
            #expect(both.contains(current) && both.contains(future))
            #expect(!current.contains(both))
        }
    }
#endif
