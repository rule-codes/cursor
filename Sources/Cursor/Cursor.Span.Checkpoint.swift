extension Cursor.Span {

    @frozen public struct Checkpoint: Equatable, Hashable {

        @usableFromInline let position: Int

        @usableFromInline
        init(position: Int) {
            self.position = position
        }
    }
}
