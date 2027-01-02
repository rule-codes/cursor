public import Cursor

extension Cursor::Cursor {

    public enum Laws {}
}

extension Cursor::Cursor.Laws {

    public static func replaying<Value: Cursor::Cursor.`Protocol` & ~Copyable & ~Escapable>(
        _ cursor: inout Value,
        _ expected: [Value.Element]
    ) throws(Value.Failure) -> Bool
    where Value.Element: Copyable & Escapable & Equatable {
        let start = cursor.checkpoint
        var read: [Value.Element] = []
        while read.count <= expected.count, let element = try cursor.next() {
            read.append(element)
        }
        let end = cursor.checkpoint
        let ended = try cursor.next() == nil
        let stayed = cursor.checkpoint == end
        var keeps = read == expected && ended && stayed

        cursor.seek(to: start)
        let returned = cursor.checkpoint == start
        keeps = keeps && returned
        for index in expected.indices {
            let mark = cursor.checkpoint
            let first = try cursor.next()
            cursor.seek(to: mark)
            let second = try cursor.next()
            keeps = keeps && first == expected[index] && second == expected[index]
        }
        let reached = cursor.checkpoint == end

        cursor.seek(to: start)
        cursor.seek(to: end)
        let after = try cursor.next()
        return keeps && reached && after == nil
    }
}
