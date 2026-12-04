#if Sequence
    public import Sequence
    public import Span

    extension Span.`Protocol`
    where Self: Sequenceable, Self: ~Copyable, Element: Copyable & Escapable {

        @inlinable
        // swift-linter:disable:next compound identifier
        // REASON: the witness of `Swift.Sequence.makeIterator()` for every `Span.Protocol` that is `Sequenceable`;
        // the extension is constrained to `Sequenceable` and declares no conformance, so the rule cannot see it.
        public consuming func makeIterator() -> Memory.Cursor<Self> {
            Memory.Cursor(self)
        }
    }

    extension Span.`Protocol`
    where Self: ~Copyable, Element: Copyable & Escapable {

        @inlinable
        public consuming func snapshot() -> Memory.Snapshot.Cursor<Element> {
            let snapshot = span.withUnsafeBufferPointer { unsafe Array($0) }
            return Memory.Snapshot.Cursor(snapshot)
        }

        @available(*, deprecated, renamed: "snapshot()")
        @inlinable
        public consuming func makeSnapshotIterator() -> Memory.Snapshot.Cursor<Element> {
            snapshot()
        }
    }
#endif
