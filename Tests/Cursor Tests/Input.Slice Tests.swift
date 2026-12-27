#if Collection
    import Cardinal
    import Cursor
    import Testing

    enum `Input.Slice Tests` {}

    extension `Input.Slice Tests` {
        @Suite
        enum `Collection Cursor Test` {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension `Input.Slice Tests`.`Collection Cursor Test`.Unit {
        @Test
        func `init from collection`() throws {
            let collection = [1, 2, 3, 4, 5]
            let slice = Cursor.Collection(collection)
            let expectedCount = 5
            #expect(slice.count == expectedCount)
            #expect(slice.first == 1)
            #expect(!slice.isEmpty)
        }

        @Test
        func `isEmpty returns true for empty slice`() throws {
            let collection: [Int] = []
            let slice = Cursor.Collection(collection)
            #expect(slice.isEmpty)
            let expectedCount = 0
            #expect(slice.count == expectedCount)
            #expect(slice.first == nil)
        }

        @Test
        func `collection traversal follows the current input position`() throws(Cursor.Collection<[Int]>.Error) {
            let collection = [1, 2, 3]
            var slice = Cursor.Collection(collection)
            _ = try slice.take()

            #expect(Array(slice.remaining) == [2, 3])

            let remaining = slice.remaining
            #expect(Array(remaining) == [2, 3])
        }

        @Test
        func `take() consumes element`() throws(Cursor.Collection<[Int]>.Error) {
            let collection = [1, 2, 3]
            var slice = Cursor.Collection(collection)
            let first = try slice.take()
            #expect(first == 1)
            let expectedCount = 2
            #expect(slice.count == expectedCount)
            #expect(slice.first == 2)
        }

        @Test
        func `take(n) advances by n elements`() throws(Cursor.Collection<[Int]>.Error) {
            let collection = [1, 2, 3, 4, 5]
            var slice = Cursor.Collection(collection)
            let three: Cardinal = 3
            try slice.take(three)
            let expectedCount = 2
            #expect(slice.count == expectedCount)
            #expect(slice.first == 4)
        }

        @Test
        func `checkpoint returns current position`() throws(Cursor.Collection<[Int]>.Error) {
            let collection = [1, 2, 3, 4, 5]
            var slice = Cursor.Collection(collection)
            _ = try slice.take()
            let cp = slice.checkpoint
            _ = try slice.take()
            #expect(slice.first == 3)
            slice.seek(to: cp)
            #expect(slice.first == 2)
        }

        @Test
        func `checkpoint and seek roundtrip`() throws(Cursor.Collection<[Int]>.Error) {
            let collection = [1, 2, 3, 4, 5]
            var slice = Cursor.Collection(collection)
            let cp = slice.checkpoint
            _ = try slice.take()
            _ = try slice.take()
            let expectedCount3 = 3
            #expect(slice.count == expectedCount3)
            slice.seek(to: cp)
            let expectedCount5 = 5
            #expect(slice.count == expectedCount5)
            #expect(slice.first == 1)
        }

        @Test
        func `subscript offset access`() throws {
            let collection = [10, 20, 30, 40, 50]
            let slice = Cursor.Collection(collection)
            let offset0: Cardinal = 0
            let offset2: Cardinal = 2
            let offset4: Cardinal = 4
            #expect(try slice.element(at: offset0) == 10)
            #expect(try slice.element(at: offset2) == 30)
            #expect(try slice.element(at: offset4) == 50)
        }

        @Test
        func `remaining returns self`() throws(Cursor.Collection<[Int]>.Error) {
            let collection = [1, 2, 3]
            var slice = Cursor.Collection(collection)
            _ = try slice.take()
            let remaining = slice.remaining
            #expect(remaining.count == slice.count)
            #expect(remaining.first == slice.first)
        }

        @Test
        func `take() throws when empty`() throws {
            let collection: [Int] = []
            var slice = Cursor.Collection(collection)
            #expect(throws: Cursor.Collection<[Int]>.Error.empty) {
                try slice.take()
            }
        }

        @Test
        func `try? take() returns nil when empty`() throws {
            let collection: [Int] = []
            var slice = Cursor.Collection(collection)
            let result: Int?
            do throws(Cursor.Collection<[Int]>.Error) {
                result = try slice.take()
            } catch {
                result = nil
            }
            #expect(result == nil)
            #expect(slice.isEmpty)
        }

        @Test
        func `try? take() consumes element`() throws {
            let collection = [1, 2, 3]
            var slice = Cursor.Collection(collection)
            let result: Int?
            do throws(Cursor.Collection<[Int]>.Error) {
                result = try slice.take()
            } catch {
                result = nil
            }
            #expect(result == 1)
            #expect(slice.first == 2)
            let expectedCount = 2
            #expect(slice.count == expectedCount)
        }
    }

    extension `Input.Slice Tests`.`Collection Cursor Test`.`Edge Case` {
        @Test
        func `single element slice`() throws(Cursor.Collection<[Int]>.Error) {
            let collection = [42]
            var slice = Cursor.Collection(collection)
            #expect(!slice.isEmpty)
            #expect(slice.first == 42)
            let cp = slice.checkpoint
            #expect(try slice.take() == 42)
            #expect(slice.isEmpty)
            slice.seek(to: cp)
            #expect(slice.first == 42)
        }

        @Test
        func `seek to checkpoint at end`() throws(Cursor.Collection<[Int]>.Error) {
            let collection = [1, 2]
            var slice = Cursor.Collection(collection)
            _ = try slice.take()
            _ = try slice.take()
            let cpAtEnd = slice.checkpoint
            #expect(slice.isEmpty)
            slice.seek(to: cpAtEnd)
            #expect(slice.isEmpty)
        }

        @Test
        func `nested checkpoint seek`() throws(Cursor.Collection<[Int]>.Error) {
            let collection = [1, 2, 3, 4, 5]
            var slice = Cursor.Collection(collection)
            let cp1 = slice.checkpoint
            _ = try slice.take()
            let cp2 = slice.checkpoint
            _ = try slice.take()
            _ = try slice.take()
            #expect(slice.first == 4)
            slice.seek(to: cp2)
            #expect(slice.first == 2)
            slice.seek(to: cp1)
            #expect(slice.first == 1)
        }

        @Test
        func `take(0) is no-op`() throws(Cursor.Collection<[Int]>.Error) {
            let collection = [1, 2, 3]
            var slice = Cursor.Collection(collection)
            let zero: Cardinal = 0
            try slice.take(zero)
            let expectedCount = 3
            #expect(slice.count == expectedCount)
            #expect(slice.first == 1)
        }

        @Test
        func `offset access after partial consumption`() throws(Cursor.Collection<[Int]>.Error) {
            let collection = [1, 2, 3, 4, 5]
            var slice = Cursor.Collection(collection)
            let two: Cardinal = 2
            try slice.take(two)
            let offset0: Cardinal = 0
            let offset2: Cardinal = 2
            #expect(try slice.element(at: offset0) == 3)
            #expect(try slice.element(at: offset2) == 5)
        }

        @Test
        func `take(n) throws when n > count`() throws {
            let collection = [1, 2, 3]
            var slice = Cursor.Collection(collection)
            let five: Cardinal = 5
            let three: Cardinal = 3
            #expect(
                throws: Cursor.Collection<[Int]>.Error.insufficientElements(
                    requested: five,
                    available: three
                )
            ) {
                try slice.take(five)
            }
        }
    }

    extension `Input.Slice Tests`.`Collection Cursor Test`.Integration {
        @Test
        func `byte parsing scenario`() throws(Cursor.Collection<[UInt8]>.Error) {
            let bytes = [UInt8](arrayLiteral: 0x48, 0x65, 0x6C, 0x6C, 0x6F)
            var input = Cursor.Collection(bytes)

            let cp = input.checkpoint
            _ = try input.take()
            _ = try input.take()
            #expect(input.first == 0x6C)

            input.seek(to: cp)
            #expect(input.first == 0x48)
        }

        @Test
        func `element(at:) total accessor`() throws(Cursor.Collection<[Int]>.Error) {
            let collection = [1, 2, 3, 4, 5]
            let input = Cursor.Collection(collection)
            let offset0: Cardinal = 0
            let offset4: Cardinal = 4

            let v0 = try input.element(at: offset0)
            let v4 = try input.element(at: offset4)
            #expect(v0 == 1)
            #expect(v4 == 5)
            let offset10: Cardinal = 10
            var threw = false
            do throws(Cursor.Collection<[Int]>.Error) {
                _ = try input.element(at: offset10)
            } catch {
                threw = true
            }
            #expect(threw)
        }
    }

    extension `Input.Slice Tests`.`Collection Cursor Test`.Unit {
        @Test
        func `next yields each element in order and then nothing`() {
            var slice = Cursor.Collection([1, 2])

            #expect(slice.next() == 1)
            #expect(slice.next() == 2)
            #expect(slice.next() == nil)
        }

        @Test
        func `consumed counts from the start of the collection`() {
            var slice = Cursor.Collection([1, 2, 3][1...])

            #expect(slice.consumed == 0)
            _ = slice.next()
            #expect(slice.consumed == 1)
        }

        @Test
        func `seek returns to an earlier checkpoint`() {
            var slice = Cursor.Collection([1, 2, 3])
            let start = slice.checkpoint
            _ = slice.next()
            _ = slice.next()

            slice.seek(to: start)

            #expect(slice.first == 1)
            #expect(slice.consumed == 0)
        }

        @Test
        func `take(n) takes every element that is left`() throws(Cursor.Collection<[Int]>.Error) {
            var slice = Cursor.Collection([1, 2, 3])
            _ = slice.next()

            try slice.take(Cardinal(2))

            #expect(slice.isEmpty)
            #expect(slice.consumed == 3)
        }

        @Test
        func `an offset equal to the count is no element`() {
            let slice = Cursor.Collection([1, 2, 3])

            #expect(throws: Cursor.Collection<[Int]>.Error.invalidOffset(3)) {
                try slice.element(at: 3)
            }
        }

        @Test
        func `a count or an offset past Int is refused`() {
            var slice = Cursor.Collection([1, 2, 3])

            #expect(
                throws: Cursor.Collection<[Int]>.Error.insufficientElements(requested: .max, available: 3)
            ) {
                try slice.take(Cardinal.max)
            }
            #expect(throws: Cursor.Collection<[Int]>.Error.invalidOffset(.max)) {
                try slice.element(at: .max)
            }
            #expect(slice.first == 1)
        }

        @Test
        func `seek to a checkpoint of a longer collection reads that collection`() {
            var long = Cursor.Collection([1, 2, 3, 4])
            _ = long.next()
            _ = long.next()
            var short = Cursor.Collection([9])

            short.seek(to: long.checkpoint)

            #expect(Array(short.remaining) == [3, 4])
            #expect(short.consumed == 2)
        }

        @Test
        func `checkpoints are ordered by position`() {
            var slice = Cursor.Collection([1, 1])
            let start = slice.checkpoint
            _ = slice.next()

            #expect(start < slice.checkpoint)
            #expect(!(slice.checkpoint < start))
            #expect(!(start < start))
            #expect(start != slice.checkpoint)
            slice.seek(to: start)
            #expect(start == slice.checkpoint)
        }

        @Test
        func `a string is read character by character`() throws(Cursor.Collection<String>.Error) {
            var slice = Cursor.Collection("e\u{301}🇳🇱a")

            #expect(slice.count == 3)
            #expect(slice.next() == "e\u{301}")
            #expect(try slice.element(at: 1) == "a")
            try slice.take(2)
            #expect(slice.next() == nil)
        }
    }
#endif
