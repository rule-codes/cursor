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
        @inlinable
        @discardableResult
        // swift-linter:disable:next compound identifier
        // REASON: mirrors Swift.RangeReplaceableCollection.removeFirst(), the throwing form of `next()`.
        public mutating func removeFirst() throws(Error) -> Element {
            guard !isEmpty else { throw .empty }
            let element = base[position]
            base.formIndex(after: &position)
            return element
        }
        // swift-linter:disable:next compound identifier
        // REASON: mirrors Swift.RangeReplaceableCollection.removeFirst(_:), with a typed count.
        public mutating func removeFirst(_ count: Cardinal) throws(Error) {
            let available = Cardinal(UInt(self.count))
            guard count <= available, let distance = Int(exactly: count) else {
                throw .insufficientElements(requested: count, available: available)
            }
            position = base.index(position, offsetBy: distance)
        }
        @available(*, deprecated, message: "rewrite: removeFirst(Cardinal(UInt($0)))")
        // swift-linter:disable:next compound identifier
        // REASON: the old Int form of removeFirst(_:), kept as a forwarder for one landing.
        public mutating func removeFirst(_ count: Int) throws(Error) {
            precondition(count >= 0, "A count is not negative")
            try removeFirst(Cardinal(UInt(count)))
        }
        public func element(at offset: Cardinal) throws(Error) -> Element {
            guard offset < Cardinal(UInt(count)), let distance = Int(exactly: offset) else {
                throw .invalidOffset(offset)
            }
            return base[base.index(position, offsetBy: distance)]
        }
        @available(*, deprecated, message: "rewrite: element(at: Cardinal(UInt($0)))")
        public func element(at offset: Int) throws(Error) -> Element {
            precondition(offset >= 0, "An offset is not negative")
            return try element(at: Cardinal(UInt(offset)))
        }
    }
    extension Cursor.Collection: Sendable where Base: Sendable, Base.Index: Sendable {}
#endif
