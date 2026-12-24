import Cursor
import Testing

private protocol Fallible {
    associatedtype Failure

    func failure() -> Failure
}

extension ArraySlice<UInt8>: Fallible {
    fileprivate func failure() -> Int { count }
}

extension Substring: Fallible {
    fileprivate func failure() -> Int { count }
}

extension Substring.UTF8View: Fallible {
    fileprivate func failure() -> Int { count }
}

@Suite
struct `Swift+Fallible Tests` {

    @Test
    func `a user's own Failure is the one a slice takes`() {
        let slice: ArraySlice<UInt8> = [0x66, 0x6F]
        #expect(slice.failure() == 2)
    }

    @Test
    func `a user's own Failure is the one a substring takes`() {
        let substring: Substring = "fo"
        #expect(substring.failure() == 2)
    }

    @Test
    func `a user's own Failure is the one a UTF-8 view takes`() {
        let view: Substring.UTF8View = Substring("fo").utf8
        #expect(view.failure() == 2)
    }
}
