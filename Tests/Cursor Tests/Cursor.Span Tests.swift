import Cursor
import Testing

@Suite
struct `Cursor.Span Tests` {

    @Test
    func `It gives each element in order, and nil past the last`() {
        let elements = [1, 2, 3]
        var cursor = Cursor.Span(elements.span)

        #expect(cursor.next() == 1)
        #expect(cursor.next() == 2)
        #expect(cursor.next() == 3)
        #expect(cursor.next() == nil)
        #expect(cursor.next() == nil)
    }

    @Test
    func `A checkpoint restores its place, also after the end`() {
        let elements = [1, 2]
        var cursor = Cursor.Span(elements.span)
        let start = cursor.checkpoint
        _ = cursor.next()
        let second = cursor.checkpoint
        _ = cursor.next()
        let end = cursor.checkpoint
        #expect(cursor.next() == nil)
        #expect(cursor.checkpoint == end)

        cursor.seek(to: second)
        #expect(cursor.checkpoint == second)
        #expect(cursor.next() == 2)
        cursor.seek(to: start)
        #expect(cursor.next() == 1)
        cursor.seek(to: end)
        #expect(cursor.next() == nil)
        #expect(Set([start, second, end]).count == 3)
    }

    @Test
    func `A part of an array is read within its bounds`() {
        let elements = [0, 1, 2, 3]
        var cursor = Cursor.Span(elements.span.extracting(1..<3))

        #expect(cursor.take { $0 < 9 } == [1, 2])
        #expect(cursor.next() == nil)
    }

    @Test
    func `An empty span has no element`() {
        var cursor = Cursor.Span([Int]().span)

        #expect(cursor.next() == nil)
    }
}
