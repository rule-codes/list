#if BufferLinked
    import Buffer_Test_Support
    import Index_Test_Support
    import Testing

    @testable import List_Linked

    enum `List Tests` {}

    extension `List Tests` {
        @Suite
        struct `List.Linked Value Tests` {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}

            @Test
            func `empty, append, prepend, first, last`() {
                var list = List<Int>.Value.Doubly()
                #expect(list.isEmpty)
                list.append(2)
                list.prepend(1)
                list.append(3)
                #expect(list.count == 3)
                #expect(list.first == 1)
                #expect(list.last == 3)
                #expect(Array(list) == [1, 2, 3])
            }

            @Test
            func `pop from the front and from the back`() {
                var list = List<Int>.Value.Doubly()
                for value in [10, 20, 30] { list.append(value) }
                #expect(list.pop(from: .front) == 10)
                #expect(list.pop(from: .back) == 30)
                #expect(Array(list) == [20])
                #expect(list.pop(from: .front) == 20)
                #expect(list.pop(from: .front) == Int?.none)
            }

            @Test
            func `a list whose nodes have no links holds one element and hands the next back`() {
                typealias Pool = Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Int>.Node<0>>
                var list = List<Int>.Linked<Pool, 0>()
                #expect(list.append(1) == nil)
                #expect(list.append(2) == 2)
                #expect(list.prepend(3) == 3)
                #expect(list.first == 1)
                var shared = List<Int>.Linked<Buffer<Pool>.Shared, 0>()
                #expect(shared.append(1) == nil)
                #expect(shared.append(2) == 2)
                #expect(shared.prepend(3) == 3)
                #expect(shared.count == 1)
            }

            @Test
            func `grows past the initial capacity`() {
                var list = List<Int>.Value.Singly()
                for value in 0..<100 { list.append(value) }
                #expect(list.count == 100)
                #expect(Array(list) == Array(0..<100))
            }

            @Test
            func `copy then mutate is independent`() {
                var a = List<Int>.Value.Doubly()
                for value in [1, 2, 3] { a.append(value) }
                var b = a
                b.append(4)
                a.prepend(0)
                #expect(Array(a) == [0, 1, 2, 3])
                #expect(Array(b) == [1, 2, 3, 4])
            }

            @Test
            func `equality is a front-to-back walk`() {
                var a = List<Int>.Value.Doubly()
                var b = List<Int>.Value.Doubly()
                for value in [1, 2, 3] {
                    a.append(value)
                    b.append(value)
                }
                #expect(a == b)
                b.append(4)
                #expect(a != b)
                _ = b.pop(from: .back)
                #expect(a == b)
            }

            @Test
            func `hash agrees with equality`() {
                var a = List<Int>.Value.Doubly()
                var b = List<Int>.Value.Doubly()
                for value in [5, 6, 7] {
                    a.append(value)
                    b.append(value)
                }
                #expect(a.hashValue == b.hashValue)
            }

            @Test
            func `a reserved capacity holds, and reserving more keeps the elements`() throws {
                var list = try List<Int>.Value.Doubly(reservingCapacity: Index<Int>.Count(UInt(8)))
                #expect(list.capacity >= Index<Int>.Count(UInt(8)))
                for value in [1, 2, 3] { list.append(value) }
                try list.reserve(minimum: Index<Int>.Count(UInt(100)))
                #expect(list.capacity >= Index<Int>.Count(UInt(100)))
                #expect(Array(list) == [1, 2, 3])
            }

            @Test
            func `a list that reserves nothing starts empty and takes elements`() throws {
                var list = try List<Int>.Value.Singly(reservingCapacity: .zero)
                #expect(list.isEmpty)
                for value in [1, 2, 3] { list.append(value) }
                #expect(Array(list) == [1, 2, 3])
            }

            @Test
            func `a capacity past the address space throws and the list keeps its elements`() throws {
                let most = Index<Int>.Count(UInt(Int.max))
                #expect(throws: __ListLinkedError.overflow) { _ = try List<Int>.Doubly(reservingCapacity: most).count }
                #expect(throws: __ListLinkedError.overflow) {
                    _ = try List<Int>.Value.Doubly(reservingCapacity: most).count
                }
                #expect(throws: __ListLinkedError.overflow) { _ = try List<Int>.Doubly.Bounded(capacity: most).count }
                #expect(throws: __ListLinkedError.overflow) {
                    _ = try List<Int>.Value.Doubly.Bounded(capacity: most).count
                }
                var list = List<Int>.Doubly()
                var value = List<Int>.Value.Doubly()
                list.append(1)
                value.append(1)
                #expect(throws: __ListLinkedError.overflow) { try list.reserve(minimum: most) }
                #expect(throws: __ListLinkedError.overflow) { try value.reserve(minimum: most) }
                #expect(list.count == 1)
                #expect(value.count == 1)
            }

            @Test
            func `a walk goes from the end it is given to the other`() {
                var list = List<Int>.Value.Doubly()
                for value in [1, 2, 3] { list.append(value) }
                var forward: [Int] = []
                list.forEach(from: .front) { (element: borrowing Int) in forward.append(copy element) }
                #expect(forward == [1, 2, 3])
                var backward: [Int] = []
                list.forEach(from: .back) { (element: borrowing Int) in backward.append(copy element) }
                #expect(backward == [3, 2, 1])
            }

            @Test
            func `a drain takes elements from the front until one fails`() {
                var list = List<Int>.Value.Doubly()
                for value in [1, 2, 9, 3] { list.append(value) }
                var drained: [Int] = []
                list.drain(while: { $0 < 5 }, into: { drained.append($0) })
                #expect(drained == [1, 2])
                #expect(Array(list) == [9, 3])
                list.drain(while: { _ in true }, into: { drained.append($0) })
                #expect(drained == [1, 2, 9, 3])
                #expect(list.isEmpty)
            }

            @Test
            func `an emptied list takes new elements and leaves its copy alone`() {
                var list = List<Int>.Value.Doubly()
                for value in [1, 2] { list.append(value) }
                let copy = list
                list.removeAll()
                #expect(list.isEmpty)
                list.append(3)
                #expect(Array(list) == [3])
                #expect(Array(copy) == [1, 2])
            }

            @Test
            func `peek does not remove`() {
                var list = List<Int>.Value.Doubly()
                for value in [1, 2, 3] { list.append(value) }
                let front = list.peek(at: .front) { copy $0 }
                let back = list.peek(at: .back) { copy $0 }
                #expect(front == 1)
                #expect(back == 3)
                #expect(list.count == 3)
            }
        }
    }

    extension `List Tests` {
        @Suite
        struct `List.Linked MoveOnly Tests` {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}

            private struct Token: ~Copyable {
                let id: Int
                init(_ id: Int) { self.id = id }
            }

            @Test
            func `Copyable element on the move-only column`() {
                var list = List<Int>.Doubly()
                list.append(1)
                list.prepend(0)
                #expect(list.count == 2)
                var seen: [Int] = []
                list.forEach { (e: borrowing Int) in seen.append(copy e) }
                #expect(seen == [0, 1])
                #expect(list.pop(from: .front) == 0)
                #expect(list.pop(from: .back) == 1)
            }

            @Test
            func `~Copyable element flows through insert, peek, remove`() {
                var list = List<Token>.Singly()
                list.append(Token(7))
                list.append(Token(8))
                let frontID = list.peek(at: .front) { (t: borrowing Token) in t.id }
                #expect(frontID == 7)
                guard let taken = list.pop(from: .front) else {
                    Issue.record("expected element")
                    return
                }
                #expect(taken.id == 7)
                _ = consume taken
            }

            @Test
            func `a reserved move-only list grows and keeps its elements`() throws {
                var list = try List<Token>.Doubly(reservingCapacity: Index<Token>.Count(UInt(1)))
                list.append(Token(1))
                try list.reserve(minimum: Index<Token>.Count(UInt(50)))
                #expect(list.capacity >= Index<Token>.Count(UInt(50)))
                list.append(Token(2))
                var ids: [Int] = []
                list.forEach { (token: borrowing Token) in ids.append(token.id) }
                #expect(ids == [1, 2])
            }

            @Test
            func `a move-only list that reserves nothing starts empty and takes elements`() throws {
                var list = try List<Token>.Doubly(reservingCapacity: .zero)
                let empty = list.isEmpty
                #expect(empty)
                list.append(Token(1))
                list.prepend(Token(0))
                var ids: [Int] = []
                list.forEach { (token: borrowing Token) in ids.append(token.id) }
                #expect(ids == [0, 1])
            }

            @Test
            func `a bounded move-only list of no capacity is refused`() throws {
                #expect(throws: __ListLinkedError.invalidCapacity) {
                    _ = try List<Token>.Doubly.Bounded(capacity: .zero)
                }
            }

            @Test
            func `a bounded move-only list refuses the element past its capacity`() throws {
                var list = try List<Token>.Doubly.Bounded(capacity: Index<Token>.Count(UInt(1)))
                try list.append(Token(1))
                #expect(throws: __ListLinkedError.overflow) { try list.prepend(Token(2)) }
                #expect(list.peek(at: .front) { (token: borrowing Token) in token.id } == 1)
            }
        }
    }

    extension `List Tests` {
        @Suite
        struct `List.Linked Bounded Tests` {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}

            @Test
            func `bounded overflows at capacity`() throws {
                var list = try List<Int>.Value.Doubly.Bounded(capacity: Index<Int>.Count(UInt(2)))
                try list.append(1)
                try list.append(2)
                #expect(list.isFull)
                var didOverflow = false
                do throws(__ListLinkedError) { try list.append(3) } catch {
                    didOverflow = (error == .overflow)
                }
                #expect(didOverflow)
                #expect(list.count == 2)
                #expect(list.pop(from: .front) == 1)
                try list.append(9)
                #expect(list.pop(from: .front) == 2)
                #expect(list.pop(from: .front) == 9)
            }

            private static func filled(_ values: [Int], capacity: UInt = 4) throws -> List<Int>.Value.Doubly.Bounded {
                var list = try List<Int>.Value.Doubly.Bounded(capacity: Index<Int>.Count(capacity))
                for value in values { try list.append(value) }
                return list
            }

            @Test
            func `a bounded list of no capacity is refused`() throws {
                #expect(throws: __ListLinkedError.invalidCapacity) { try Self.filled([], capacity: 0) }
            }

            @Test
            func `a bounded list gives its elements from either end`() throws {
                var list = try Self.filled([2, 3])
                try list.prepend(1)
                #expect(Array(list) == [1, 2, 3])
                #expect(list.first == 1)
                #expect(list.last == 3)
                #expect(list.peek(at: .back) { copy $0 } == 3)
                var forward: [Int] = []
                list.forEach { (element: borrowing Int) in forward.append(copy element) }
                #expect(forward == [1, 2, 3])
                var fromFront: [Int] = []
                list.forEach(from: .front) { (element: borrowing Int) in fromFront.append(copy element) }
                #expect(fromFront == [1, 2, 3])
                var backward: [Int] = []
                list.forEach(from: .back) { (element: borrowing Int) in backward.append(copy element) }
                #expect(backward == [3, 2, 1])
            }

            @Test
            func `an emptied bounded list has its whole capacity again`() throws {
                var list = try Self.filled([1, 2], capacity: 2)
                #expect(list.isFull)
                list.removeAll()
                #expect(list.isEmpty)
                try list.append(3)
                try list.append(4)
                #expect(Array(list) == [3, 4])
            }

            @Test
            func `bounded lists are equal and hash alike by their elements, not their capacity`() throws {
                let small = try Self.filled([1, 2], capacity: 2)
                let large = try Self.filled([1, 2], capacity: 9)
                #expect(small == large)
                #expect(small.hashValue == large.hashValue)
                #expect(small != (try Self.filled([2, 1])))
                #expect(small != (try Self.filled([1])))
            }
        }
    }
#endif
