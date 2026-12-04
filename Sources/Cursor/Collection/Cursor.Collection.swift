#if Collection
    public import Cardinal
    public import Carrier
    import Checkpoint
    import Iterator

    extension Cursor {
        public struct Collection<Base: Swift::Collection> {
            private let base: Base
            private var position: Base.Index

            public init(_ base: Base) {
                self.base = base
                self.position = base.startIndex
            }
        }
    }

    extension Cursor.Collection: Cursor.`Protocol` {
        public typealias Element = Base.Element
        public typealias Failure = Never
        public typealias Checkpoint = Base.Index
    }

    extension Cursor.Collection {
        public var checkpoint: Checkpoint { position }
        public var count: Int { base.distance(from: position, to: base.endIndex) }
        public var consumed: Int { base.distance(from: base.startIndex, to: position) }
        public var isEmpty: Bool { position == base.endIndex }
        public var first: Element? { isEmpty ? nil : base[position] }
        public var remaining: Base.SubSequence { base[position...] }

        public mutating func next() -> Element? {
            guard !isEmpty else { return nil }
            let element = base[position]
            base.formIndex(after: &position)
            return element
        }
        private func isValid(_ candidate: Base.Index) -> Bool {
            var index = base.startIndex
            while index != base.endIndex {
                if index == candidate { return true }
                base.formIndex(after: &index)
            }
            return candidate == base.endIndex
        }
        public mutating func seek(to checkpoint: Checkpoint) {
            precondition(isValid(checkpoint), "Checkpoint is not an index in this collection")
            position = checkpoint
        }
        public mutating func restore(to checkpoint: Checkpoint) throws(Error) {
            guard isValid(checkpoint) else { throw .invalidCheckpoint }
            position = checkpoint
        }
        @discardableResult
        // swift-linter:disable:next compound identifier
        // REASON: mirrors Swift.RangeReplaceableCollection.removeFirst(), the throwing form of `next()`.
        public mutating func removeFirst() throws(Error) -> Element {
            guard let value = next() else { throw .empty }
            return value
        }
        // swift-linter:disable:next compound identifier
        // REASON: mirrors Swift.RangeReplaceableCollection.removeFirst(_:), with a typed count.
        public mutating func removeFirst(
            _ count: some Carrier::Carrier.`Protocol`<Cardinal>
        ) throws(Error) {
            let requested = count.underlying
            let available = Cardinal(UInt(self.count))
            guard requested <= available, let distance = Int(exactly: requested) else {
                throw .insufficientElements(requested: requested, available: available)
            }
            position = base.index(position, offsetBy: distance)
        }
        public func element(
            at offset: some Carrier::Carrier.`Protocol`<Cardinal>
        ) throws(Error) -> Element {
            let offset = offset.underlying
            guard offset < Cardinal(UInt(count)), let distance = Int(exactly: offset) else {
                throw .invalidOffset(offset)
            }
            return base[base.index(position, offsetBy: distance)]
        }
    }
    extension Cursor.Collection: Sendable where Base: Sendable, Base.Index: Sendable {}
#endif
