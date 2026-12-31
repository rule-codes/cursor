#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cursor
    import Testing

    extension Allocations {
        static let spanElements = [1, 2, 3]

        @Test
        func `Cursor.Span.init(_:) makes no allocation`() {
            Self.record("Cursor.Span.init(_:)", expected: 0) {
                let cursor = Cursor.Span(Self.spanElements.span)
                Benchmark.consume(cursor.checkpoint)
            }
        }

        @Test
        func `Cursor.Span.next() makes no allocation`() {
            Self.record("Cursor.Span.next()", expected: 0) {
                var cursor = Cursor.Span(Self.spanElements.span)
                Benchmark.consume(cursor.next())
            }
        }

        @Test
        func `Cursor.Span.checkpoint makes no allocation`() {
            Self.record("Cursor.Span.checkpoint", expected: 0) {
                Benchmark.consume(Cursor.Span(Self.spanElements.span).checkpoint)
            }
        }

        @Test
        func `Cursor.Span.seek(to:) makes no allocation`() {
            let mark = Cursor.Span(Self.spanElements.span).checkpoint
            Self.record("Cursor.Span.seek(to:)", expected: 0) {
                var cursor = Cursor.Span(Self.spanElements.span)
                cursor.seek(to: mark)
                Benchmark.consume(cursor.checkpoint)
            }
        }
    }
#endif
