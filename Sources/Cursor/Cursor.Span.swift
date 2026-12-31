extension Cursor {

    @frozen public struct Span<Element>: ~Escapable {

        @usableFromInline let elements: Swift::Span<Element>

        @usableFromInline var position = 0

        @inlinable
        @_lifetime(copy elements)
        public init(_ elements: Swift::Span<Element>) {
            self.elements = elements
        }
    }
}

extension Cursor.Span: Cursor.`Protocol` {

    public typealias Failure = Never

    @inlinable
    public var checkpoint: Checkpoint { Checkpoint(position: position) }

    @inlinable
    public mutating func seek(to checkpoint: Checkpoint) {
        position = checkpoint.position
    }

    @inlinable
    public mutating func next() -> Element? {
        guard position < elements.count else { return nil }
        let element = elements[position]
        position += 1
        return element
    }
}

extension Cursor.Span: Swift.Sendable where Element: Swift.Sendable {}
