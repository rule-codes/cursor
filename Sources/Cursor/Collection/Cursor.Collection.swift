#if Collection
    public import Cardinal
    import Checkpoint
    import Iterator

    extension Cursor {
        @frozen public struct Collection<Base: Swift::Collection> {
            @usableFromInline let base: Base
            @usableFromInline var position: Base.Index

            public init(_ base: Base) {
                self.base = base
                self.position = base.startIndex
            }
        }
    }

    extension Cursor.Collection: Cursor.`Protocol` {
        public typealias Element = Base.Element
        public typealias Failure = Never
    }

    extension Cursor.Collection {
        @inlinable
        public var checkpoint: Checkpoint { Checkpoint(self) }
        @inlinable
        public var count: Int { base.distance(from: position, to: base.endIndex) }
        public var consumed: Int { base.distance(from: base.startIndex, to: position) }
        @inlinable
        public var isEmpty: Bool { position == base.endIndex }
        @inlinable
        public var first: Element? { isEmpty ? nil : base[position] }
        @inlinable
        public var remaining: Base.SubSequence { base[position...] }

        @inlinable
        public mutating func next() -> Element? {
            guard let element = first else { return nil }
            base.formIndex(after: &position)
            return element
        }
        @inlinable
        public mutating func seek(to checkpoint: Checkpoint) {
            self = checkpoint.cursor
        }
        @inlinable
        @discardableResult
        public mutating func take() throws(Error) -> Element {
            guard let element = next() else { throw .empty }
            return element
        }
        @inlinable
        public mutating func take(_ count: Cardinal) throws(Error) {
            let available = self.count
            guard let distance = Int(exactly: count), distance <= available else {
                throw .insufficientElements(requested: count, available: Cardinal(UInt(available)))
            }
            position = base.index(position, offsetBy: distance)
        }
        @inlinable
        public func element(at offset: Cardinal) throws(Error) -> Element {
            guard let distance = Int(exactly: offset), distance < count else { throw .invalidOffset(offset) }
            return base[base.index(position, offsetBy: distance)]
        }
    }
    extension Cursor.Collection: Sendable where Base: Sendable, Base.Index: Sendable {}
    extension Cursor.Collection: Equatable where Base: Equatable, Base.Index: Equatable {}
    extension Cursor.Collection: Hashable where Base: Hashable, Base.Index: Hashable {}
#endif
