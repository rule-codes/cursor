#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cursor
    import Testing

    extension Allocations {
        // SAFETY: set once at first use and never mutated.
        nonisolated(unsafe) static let collectionCursor = Cursor.Collection([1, 2, 3])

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
            Self.record("Cursor.Collection.seek(to:)", expected: 0) {
                var cursor = Self.collectionCursor
                cursor.seek(to: 2)
                Benchmark.consume(cursor.checkpoint)
            }
        }

        @Test
        func `Cursor.Collection.restore(to:) makes no allocation`() {
            Self.record("Cursor.Collection.restore(to:)", expected: 0) {
                var cursor = Self.collectionCursor
                do { Benchmark.consume(try cursor.restore(to: 1)) } catch { Benchmark.consume(0) }
            }
        }
    }
#endif
