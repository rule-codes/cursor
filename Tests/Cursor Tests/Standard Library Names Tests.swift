import Cursor
import Testing

private protocol Report {
    associatedtype Failure
    associatedtype Checkpoint

    func failure() -> Failure
    func mark() -> Checkpoint
}

extension ArraySlice: Report where Element == UInt8 {
    fileprivate func failure() -> String { "failed" }
    fileprivate func mark() -> Int { count }
}

extension Substring: Report {
    fileprivate func failure() -> String { "failed" }
    fileprivate func mark() -> Int { count }
}

extension `Cursor Tests` {
    @Suite
    struct `Standard library types keep the names a user gives them` {}
}

extension `Cursor Tests`.`Standard library types keep the names a user gives them` {

    @Test
    func `A slice conforms to a user's protocol with a failure and a checkpoint`() {
        let slice: ArraySlice<UInt8> = [1, 2][...]

        #expect(slice.failure() == "failed")
        #expect(slice.mark() == 2)
    }

    @Test
    func `A substring conforms to a user's protocol with a failure and a checkpoint`() {
        let substring: Substring = "ab"

        #expect(substring.failure() == "failed")
        #expect(substring.mark() == 2)
    }
}
