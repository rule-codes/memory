#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Bit
    import Cardinal
    import Index
    import Memory
    import Tagged
    import Testing

    extension Allocations {
        @Test
        func `Memory.Address.init from a raw pointer makes no allocation`() {
            let pointer = unsafe UnsafeRawPointer(Self.start)
            Self.record("Memory.Address.init(_: UnsafeRawPointer)", expected: 0) {
                Benchmark.consume(unsafe Memory.Address(pointer))
            }
        }

        @Test
        func `Memory.Address.init from a mutable typed pointer makes no allocation`() {
            let pointer = unsafe Self.integers
            Self.record("Memory.Address.init(_: UnsafeMutablePointer<T>)", expected: 0) {
                Benchmark.consume(unsafe Memory.Address(pointer))
            }
        }

        @Test
        func `Memory.Address.init from a mutable raw pointer makes no allocation`() {
            let pointer = unsafe Self.start
            Self.record("Memory.Address.init(_: UnsafeMutableRawPointer)", expected: 0) {
                Benchmark.consume(unsafe Memory.Address(pointer))
            }
        }

        @Test
        func `Memory.Address.init from an optional raw pointer makes no allocation`() {
            let pointer: UnsafeRawPointer? = unsafe UnsafeRawPointer(Self.start)
            Self.record("Memory.Address.init(_: UnsafeRawPointer?)", expected: 0) {
                do throws(Memory.Address.Memory::Error) {
                    Benchmark.consume(unsafe try Memory.Address(pointer))
                } catch {
                    preconditionFailure("the pointer is not null: \(error)")
                }
            }
        }

        @Test
        func `Memory.Address.init from an optional typed pointer makes no allocation`() {
            let pointer: UnsafePointer<Int>? = unsafe UnsafePointer(Self.integers)
            Self.record("Memory.Address.init(_: UnsafePointer<T>?)", expected: 0) {
                do throws(Memory.Address.Memory::Error) {
                    Benchmark.consume(unsafe try Memory.Address(pointer))
                } catch {
                    preconditionFailure("the pointer is not null: \(error)")
                }
            }
        }

        @Test
        func `Memory.Address.init from an optional mutable typed pointer makes no allocation`() {
            let pointer: UnsafeMutablePointer<Int>? = unsafe Self.integers
            Self.record("Memory.Address.init(_: UnsafeMutablePointer<T>?)", expected: 0) {
                do throws(Memory.Address.Memory::Error) {
                    Benchmark.consume(unsafe try Memory.Address(pointer))
                } catch {
                    preconditionFailure("the pointer is not null: \(error)")
                }
            }
        }

        @Test
        func `Memory.Address.init from an optional mutable raw pointer makes no allocation`() {
            let pointer: UnsafeMutableRawPointer? = unsafe Self.start
            Self.record("Memory.Address.init(_: UnsafeMutableRawPointer?)", expected: 0) {
                do throws(Memory.Address.Memory::Error) {
                    Benchmark.consume(unsafe try Memory.Address(pointer))
                } catch {
                    preconditionFailure("the pointer is not null: \(error)")
                }
            }
        }

        @Test
        func `Memory.Address.bitPattern makes no allocation`() {
            let address = Self.address
            Self.record("Memory.Address.bitPattern", expected: 0) {
                Benchmark.consume(address.bitPattern)
            }
        }

        @Test
        func `Memory.Address.pointer makes no allocation`() {
            let address = Self.address
            Self.record("Memory.Address.pointer", expected: 0) {
                Benchmark.consume(unsafe address.pointer)
            }
        }

        @Test
        func `UnsafeMutableRawPointer.init from an address makes no allocation`() {
            let address = Self.address
            Self.record("Swift::UnsafeMutableRawPointer.init(_: Memory.Address)", expected: 0) {
                Benchmark.consume(unsafe UnsafeMutableRawPointer(address))
            }
        }

        @Test
        func `UnsafeMutableRawPointer.init from a tagged address makes no allocation`() {
            let address = Tagged<Int, Memory.Address>(_unchecked: Self.address)
            Self.record("Swift::UnsafeMutableRawPointer.init(_: Tagged<Tag, Memory.Address>)", expected: 0) {
                Benchmark.consume(unsafe UnsafeMutableRawPointer(address))
            }
        }

        @Test
        func `UnsafeRawPointer.init from an address makes no allocation`() {
            let address = Self.address
            Self.record("Swift::UnsafeRawPointer.init(_: Memory.Address)", expected: 0) {
                Benchmark.consume(unsafe UnsafeRawPointer(address))
            }
        }

        @Test
        func `UnsafeRawPointer.init from a tagged address makes no allocation`() {
            let address = Tagged<Int, Memory.Address>(_unchecked: Self.address)
            Self.record("Swift::UnsafeRawPointer.init(_: Tagged<Tag, Memory.Address>)", expected: 0) {
                Benchmark.consume(unsafe UnsafeRawPointer(address))
            }
        }

        @Test
        func `UnsafeMutableRawPointer.init from an address known not to be null makes no allocation`() {
            let address = Self.address
            Self.record("Swift::UnsafeMutableRawPointer.init(unchecked:)", expected: 0) {
                Benchmark.consume(unsafe UnsafeMutableRawPointer(unchecked: address))
            }
        }

        @Test
        func `UnsafeRawPointer.init from an address known not to be null makes no allocation`() {
            let address = Self.address
            Self.record("Swift::UnsafeRawPointer.init(unchecked:)", expected: 0) {
                Benchmark.consume(unsafe UnsafeRawPointer(unchecked: address))
            }
        }

        @Test
        func `Memory.Alignment.isAligned of a raw pointer makes no allocation`() {
            let pointer = unsafe UnsafeRawPointer(Self.start)
            Self.record("Memory.Alignment.isAligned(_: UnsafeRawPointer)", expected: 0) {
                Benchmark.consume(unsafe Memory.Alignment.`16`.isAligned(pointer))
            }
        }

        @Test
        func `Memory.Alignment.isAligned of a mutable raw pointer makes no allocation`() {
            let pointer = unsafe Self.start
            Self.record("Memory.Alignment.isAligned(_: UnsafeMutableRawPointer)", expected: 0) {
                Benchmark.consume(unsafe Memory.Alignment.`16`.isAligned(pointer))
            }
        }

        @Test
        func `Int.init from a page size makes no allocation`() {
            let size = Memory.Page.Size(_unchecked: Cardinal(UInt(4096)))
            Self.record("Swift::Int.init(_: Memory.Page.Size)", expected: 0) {
                Benchmark.consume(Int(size))
            }
        }

        @Test
        func `Int.init from a capacity makes no allocation`() {
            let capacity = Memory.Capacity(_unchecked: Cardinal(UInt(4096)))
            Self.record("Swift::Int.init(_: Memory.Capacity)", expected: 0) {
                Benchmark.consume(Int(capacity))
            }
        }

        @Test
        func `UInt64.init from a capacity makes no allocation`() {
            let capacity = Memory.Capacity(_unchecked: Cardinal(UInt(4096)))
            Self.record("Swift::UInt64.init(_:)", expected: 0) {
                Benchmark.consume(UInt64(capacity))
            }
        }

        @Test
        func `Memory.Page.Size.alignment makes no allocation`() {
            let size = Memory.Page.Size(_unchecked: Cardinal(UInt(4096)))
            Self.record("Memory.Page.Size.alignment", expected: 0) {
                do throws(Memory.Alignment.Error) {
                    Benchmark.consume(try size.alignment)
                } catch {
                    preconditionFailure("4096 is a power of two: \(error)")
                }
            }
        }

        @Test
        func `Memory.Shift.init from a bit count makes no allocation`() {
            let count = Index<Bit>.Count(_unchecked: Cardinal(UInt(12)))
            Self.record("Memory.Shift.init(_:)", expected: 0) {
                do throws(Memory.Shift.Error) {
                    Benchmark.consume(try Memory.Shift(count))
                } catch {
                    preconditionFailure("a shift of 12 bits is valid: \(error)")
                }
            }
        }
    }
#endif
