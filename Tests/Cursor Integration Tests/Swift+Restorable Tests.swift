import Cursor
import Testing

private protocol Restorable {
    associatedtype Checkpoint

    func mark() -> Checkpoint
}

extension ArraySlice<UInt8>: Restorable {
    fileprivate func mark() -> Int { count }
}

extension Substring: Restorable {
    fileprivate func mark() -> Int { count }
}

extension Substring.UTF8View: Restorable {
    fileprivate func mark() -> Int { count }
}

@Suite
struct `Swift+Restorable Tests` {

    @Test
    func `a user's own Checkpoint is the one a slice takes`() {
        let slice: ArraySlice<UInt8> = [0x66, 0x6F]
        #expect(slice.mark() == 2)
    }

    @Test
    func `a user's own Checkpoint is the one a substring takes`() {
        let substring: Substring = "fo"
        #expect(substring.mark() == 2)
    }

    @Test
    func `a user's own Checkpoint is the one a UTF-8 view takes`() {
        let view: Substring.UTF8View = Substring("fo").utf8
        #expect(view.mark() == 2)
    }
}
