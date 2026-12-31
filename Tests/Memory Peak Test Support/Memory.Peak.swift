public import Cardinal
public import Memory
import Synchronization

@_extern(c, "__sanitizer_install_malloc_and_free_hooks")
private func install(
    _ allocated: @convention(c) (UnsafeRawPointer?, Int) -> Void,
    freed: @convention(c) (UnsafeRawPointer?) -> Void
) -> CInt

@_extern(c, "__sanitizer_get_allocated_size")
private func size(_ pointer: UnsafeRawPointer?) -> Int

extension Memory {
    public enum Peak {}
}

extension Memory.Peak {
    private static let held = Atomic<Int>(0)

    private static let highest = Atomic<Int>(0)

    private static let isCounted: Bool =
        unsafe install(
            { _, size in
                let now = Memory.Peak.held.add(size, ordering: .relaxed).newValue
                Memory.Peak.highest.max(now, ordering: .relaxed)
            },
            freed: { pointer in
                Memory.Peak.held.subtract(unsafe size(pointer), ordering: .relaxed)
            }
        ) != 0

    public static func within<Value, Failure>(
        _ limit: Cardinal,
        _ body: () throws(Failure) -> Value
    ) throws(Failure) -> Value {
        if !isCounted { fatalError("the address sanitizer counts no memory") }
        let before = held.load(ordering: .relaxed)
        highest.store(before, ordering: .relaxed)
        defer {
            let most = highest.load(ordering: .relaxed) - before
            if most > Int(clamping: limit) { fatalError("\(most) bytes were held at once, more than \(limit)") }
        }
        return try body()
    }
}
