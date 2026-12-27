#if Collection
    extension Cursor.Collection {
        @frozen public struct Checkpoint {
            @usableFromInline let cursor: Cursor.Collection<Base>

            @usableFromInline init(_ cursor: Cursor.Collection<Base>) { self.cursor = cursor }
        }
    }

    extension Cursor.Collection.Checkpoint: Comparable {
        @inlinable
        public static func == (lhs: Self, rhs: Self) -> Bool { lhs.cursor.position == rhs.cursor.position }

        @inlinable
        public static func < (lhs: Self, rhs: Self) -> Bool { lhs.cursor.position < rhs.cursor.position }
    }

    extension Cursor.Collection.Checkpoint: Sendable where Base: Sendable, Base.Index: Sendable {}
#endif
