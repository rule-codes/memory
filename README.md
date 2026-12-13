# memory

Use this package when you work with raw bytes by address: checking or rounding to a power-of-two alignment, holding a pointer as a typed address, owning an allocation, or adopting memory that some other runtime will free. Start from `Memory.Alignment` for alignment arithmetic, `Memory.Address` for addresses, `Memory.Heap` to own an allocation this process makes, and `Memory.Foreign` to own a region released by a finalizer you supply. `Memory.Map`, `Memory.Lock` and `Memory.Shared` hold only the vocabulary for mapped, locked and shared memory: this package makes no system calls, so a platform package does the mapping and hands its unmap and release actions in as closures. For a container of typed elements rather than raw bytes, use buffer; for borrowed views, use span.

Use this package to hand out addresses from a memory region you already own. Wrap the region in `Memory.Allocator<Resource>.Arena` when allocations are released all at once, or in `Memory.Allocator<Resource>.Pool` when equally sized blocks are freed one by one. Write generic code against `Memory.Allocating` or `Memory.Pooling`. `Memory.Allocator<Resource>` on its own is a passthrough that hands out the whole region. The backing region can be a `Memory.Heap`, a `Memory.Inline<n>` stored in the value itself, or a `Memory.Small<inlineCapacity>` that is stored inline or on the heap, chosen once from the requested size. Use `Memory.Aligned` instead when you need one owned, growable and aligned byte buffer rather than an allocator. `Growth.Policy.paged(_:)` rounds a growth policy's capacity up to an alignment, and `Ratio<From, Memory>.stride` gives a type's stride in bytes.

## Laws

- `Memory.Alignment` rounds modulo the integer type it is given. `align(up:)` wraps past the type's maximum (16-byte alignment of `UInt8.max` is `0`); `align(upReportingOverflow:)` returns the same value and says whether it wrapped. `align(down:)` rounds toward negative infinity for signed values (`Int8(-17)` becomes `-32`).
- An alignment must be narrower than the integer type it is applied to. `magnitude`, `mask`, `isAligned`, `align(up:)`, `align(down:)` and `align(upReportingOverflow:)` trap when the shift is at or above that type's bit width, instead of returning zero or all ones. Call `validated(for:)` first to get a thrown error instead of a trap. An alignment equal to a signed type's sign bit is valid: its magnitude is that type's `min` and its mask is its `max`.
- Alignments compare by magnitude.
- The null address has no pointer: converting a `Memory.Address` to a pointer traps on null, while building one from an optional pointer throws.
- `Memory.Heap` frees its bytes with `deallocate()` when dropped, so `init(adopting:capacity:)` only accepts memory from `UnsafeMutableRawPointer.allocate`. `take()` hands the pointer and capacity back without freeing them. A heap whose capacity exceeds `Int.max` traps at construction; a zero-byte heap is valid. A borrow that throws leaves the heap owned and unchanged.
- `Memory.Foreign` runs its finalizer exactly once, when it is dropped. `take()` never runs it: it returns the region and finalizer, and the caller becomes responsible for calling the finalizer or adopting both again. Anything the finalizer captures stays alive until then. Adopting an empty region traps.
- `Memory.Map` calls its unmap closure exactly once, when dropped, and only if it still holds a region. Its `span` covers `userLength` bytes starting `offsetDelta` past the region base, and traps once the region is gone. A `Memory.Map.Region` copied out of a map is plain metadata: it does not keep the mapping alive.
- `Memory.Lock.Token` runs its release action at most once: on `release()`, or otherwise when it is dropped.
- `Memory.Cursor` reads from its base's live span on every `next()`. `makeSnapshotIterator()` copies the elements once, so a `Memory.Snapshot.Cursor` does not see later writes.
- With the `TaggedMemory` trait, the allocate, initialize, copy, bind and subscript extensions on the standard pointer types clamp a `Cardinal` count or `Memory.Address` index anything above `Int.max` to `Int.max` without trapping.

### Allocators

**Passthrough.** `Memory.Allocator<Resource>` returns the region's base for every request and does not track what it has handed out. A request larger than the region's capacity traps. Deallocation does nothing.

**Arena.** Each allocation advances a cursor.
- Alignment is measured against the actual address (region base plus cursor), not against the offset into the region. The padding counts towards `allocated`, even for a zero-byte request.
- A failed allocation leaves the cursor and every earlier allocation untouched. The available count it reports is the capacity left after padding. It is zero when the padding alone overruns the region, or when the address arithmetic would overflow the address space.
- Deallocation does nothing. Only `reset()` reclaims memory, and it reclaims all of it: it moves the cursor back to the start without clearing any bytes.

**Pool.**
- The slot stride is the slot size rounded up to the slot alignment. Capacity is the backing capacity divided by the stride, and the remainder is never used. Construction fails when the backing cannot hold one slot.
- A free slot stores the free-list link in its first bytes. That is why the slot size must be at least the size of `Index<Memory.Pool.Slot>`, and why a slot's contents are lost when it is deallocated.
- Freed slots are reused before any never-used slot, the most recently freed first. A slot's address is the base plus the index times the stride, and it does not change while the pool exists.
- Deallocating a slot that is not live fails as a double free. Deallocating a pointer that lies outside the pool or not on a slot boundary fails as a foreign pointer.
- Through `Memory.Allocating`, each served request takes one whole slot. A request is served when its count is at most the stride and the slot alignment is a multiple of its alignment. A rejected request uses up no slot.
- `reset()` forgets every allocation at once and leaves slot contents untouched.

**Small.** `Memory.Small<inlineCapacity>` chooses its storage once, when it is created. It stays inline when the requested byte count is at most `inlineCapacity`. Otherwise it uses a `Memory.Heap` of exactly the requested count. It never switches storage afterwards.

**Inline.** `Memory.Inline<n>` reports the address of its own storage as its base. That address changes when the value is moved, so addresses taken from an allocator over it stay valid only while that allocator stays where it is.

**Aligned.**
- A new `Memory.Aligned` has uninitialized bytes unless it is created with `zeroed`.
- When the requested minimum already fits in `count`, `ensureCapacity` and `reserveDiscardingContents` do nothing and do not consult the growth policy.
- Otherwise the new count is the larger of the minimum and the growth policy's proposal. The buffer is reallocated at a new address with the same alignment and growth policy. `ensureCapacity` copies the old bytes across and `reserveDiscardingContents` does not.
- If the growth policy fails, the buffer, its address and its bytes stay as they were.
- `Growth.Policy.paged(_:)` proposes the least positive count at or above the current one that the alignment divides, and throws `overflow` when that count would wrap.
