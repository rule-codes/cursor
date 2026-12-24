import Cursor
import Testing

extension ArraySlice<UInt8> {
    fileprivate var checkpoint: Int { count }

    fileprivate mutating func next() -> UInt8? { 7 }

    fileprivate mutating func seek(to offset: Int) { self = dropFirst(offset) }
}

extension Substring {
    fileprivate var checkpoint: Int { count }

    fileprivate mutating func next() -> Character? { "z" }

    fileprivate mutating func seek(to offset: Int) { self = dropFirst(offset) }
}

@Suite
struct `Swift+Member Tests` {

    @Test
    func `a user's own checkpoint is chosen on a slice`() {
        let slice: ArraySlice<UInt8> = [0x66, 0x6F]
        let mark = slice.checkpoint
        #expect(mark == 2)
    }

    @Test
    func `a user's own checkpoint is chosen on a substring`() {
        let substring: Substring = "fo"
        let mark = substring.checkpoint
        #expect(mark == 2)
    }

    @Test
    func `a user's own next is chosen on a slice`() {
        var slice: ArraySlice<UInt8> = [0x66, 0x6F]
        let element = slice.next()
        #expect(element == 7)
        #expect(slice.count == 2)
    }

    @Test
    func `a user's own next is chosen on a substring`() {
        var substring: Substring = "fo"
        let element = substring.next()
        #expect(element == "z")
        #expect(substring.count == 2)
    }

    @Test
    func `a user's own seek is chosen on a slice`() {
        var slice: ArraySlice<UInt8> = [0x66, 0x6F]
        slice.seek(to: 1)
        #expect(Array(slice) == [0x6F])
    }

    @Test
    func `a user's own seek is chosen on a substring`() {
        var substring: Substring = "fo"
        substring.seek(to: 1)
        #expect(substring == "o")
    }
}
