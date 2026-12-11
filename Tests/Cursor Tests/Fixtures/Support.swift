import Cursor

struct `Owned Value`: ~Copyable {
    let value: Int
}

struct `Producing Cursor`: Cursor.`Protocol`, ~Copyable {
    var position = 0
}

extension `Producing Cursor` {
    typealias Element = `Owned Value`
    typealias Failure = Never

    var checkpoint: Int { position }

    mutating func seek(to checkpoint: Int) {
        position = checkpoint
    }

    mutating func next() -> `Owned Value`? {
        guard position < 2 else { return nil }
        defer { position += 1 }
        return `Owned Value`(value: position)
    }
}

struct `Borrowed Cursor`: Cursor.`Protocol`, ~Copyable, ~Escapable {
    let values: Span<Int>
    var position = 0

    @_lifetime(copy values)
    init(_ values: Span<Int>) {
        self.values = values
    }
}

extension `Borrowed Cursor` {
    typealias Element = Span<Int>
    typealias Failure = Never

    var checkpoint: Int { position }

    mutating func seek(to checkpoint: Int) {
        position = checkpoint
    }

    @_lifetime(&self)
    mutating func next() -> Span<Int>? {
        guard position < values.count else { return nil }
        let result = values.extracting(position..<(position + 1))
        position += 1
        return result
    }
}

@_lifetime(&cursor)
func advance<C: Cursor.`Protocol` & ~Copyable & ~Escapable>(
    _ cursor: inout C
) throws(C.Failure) -> C.Element?
where C.Element: ~Copyable & ~Escapable {
    try cursor.next()
}

func discard(_ value: consuming `Owned Value`) {}
