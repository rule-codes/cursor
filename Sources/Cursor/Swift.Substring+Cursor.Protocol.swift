public import Checkpoint
public import Iterator

extension Swift::Substring: @retroactive Iterator.`Protocol`, Cursor.`Protocol` {

    @_implements(Iterator::Iterator.`Protocol`,Failure)
    public typealias _IteratorFailure = Never

    @_disfavoredOverload
    @inlinable
    public mutating func next() -> Character? {
        popFirst()
    }
}
