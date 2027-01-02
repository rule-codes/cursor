import Cursor
import Cursor_Test_Support
import Testing

extension Cursor::Cursor.Laws {
    @Suite struct Unit {

        @Test(arguments: [[], [1], [1, 2, 3]] as [[Int]])
        func `A cursor reads the same elements again from a checkpoint it gave`(elements: [Int]) {
            var cursor = Cursor::Cursor.Span(elements.span)
            let keeps = Cursor::Cursor.Laws.replaying(&cursor, elements)
            #expect(keeps)
        }
    }
}
