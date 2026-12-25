public import Checkpoint
public import Iterator

extension Swift::ArraySlice: @retroactive Iterator.`Protocol`, Cursor.`Protocol`
where Element: Equatable {

    @_implements(Iterator::Iterator.`Protocol`,Failure)
    public typealias _IteratorFailure = Never

    @_disfavoredOverload
    @inlinable
    public mutating func next() -> Element? {
        guard startIndex < endIndex else { return nil }
        let element = self[startIndex]
        self = self[(startIndex + 1)..<endIndex]
        return element
    }
}
