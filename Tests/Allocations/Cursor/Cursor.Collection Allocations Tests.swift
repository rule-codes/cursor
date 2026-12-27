#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cursor
    import Testing

    extension Allocations {
        static let collectionCursor = Cursor.Collection([1, 2, 3])

        @Test
        func `Cursor.Collection.take() makes no allocation`() {
            Self.record("Cursor.Collection.take()", expected: 0) {
                var cursor = Self.collectionCursor
                do { Benchmark.consume(try cursor.take()) } catch { Benchmark.consume(0) }
            }
        }

        @Test
        func `Cursor.Collection.take(_:) makes no allocation`() {
            Self.record("Cursor.Collection.take(_:)", expected: 0) {
                var cursor = Self.collectionCursor
                do { Benchmark.consume(try cursor.take(Cardinal(2))) } catch { Benchmark.consume(0) }
            }
        }

        @Test
        func `Cursor.Collection.seek(to:) makes no allocation`() {
            let mark = Self.collectionCursor.checkpoint
            Self.record("Cursor.Collection.seek(to:)", expected: 0) {
                var cursor = Self.collectionCursor
                cursor.seek(to: mark)
                Benchmark.consume(cursor.count)
            }
        }

        @Test
        func `Cursor.Collection.Checkpoint.==(_:_:) makes no allocation`() {
            let mark = Self.collectionCursor.checkpoint
            Self.record("Cursor.Collection.Checkpoint.==(_:_:)", expected: 0) { Benchmark.consume(mark == mark) }
        }

        @Test
        func `Cursor.Collection.Checkpoint.<(_:_:) makes no allocation`() {
            let mark = Self.collectionCursor.checkpoint
            Self.record("Cursor.Collection.Checkpoint.<(_:_:)", expected: 0) { Benchmark.consume(mark < mark) }
        }
    }
#endif
