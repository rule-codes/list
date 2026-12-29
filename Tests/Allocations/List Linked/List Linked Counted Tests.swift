#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Index
    import List
    import List_Linked
    import Testing

    extension Allocations {
        typealias Doubly = List<Int>.Value.Doubly
        typealias Bounded = List<Int>.Value.Doubly.Bounded

        static func doubly() throws -> Doubly {
            var list = try Doubly(reservingCapacity: Index<Int>.Count(UInt(8)))
            list.append(1)
            list.append(2)
            list.append(3)
            return list
        }

        static func bounded() throws(Bounded.Error) -> Bounded {
            var list = try Bounded(capacity: Index<Int>.Count(UInt(8)))
            try list.append(1)
            try list.append(2)
            try list.append(3)
            return list
        }

        @Test
        func `List Linked unbounded calls`() throws {
            let held = try Self.doubly()
            let other = try Self.doubly()
            var list = try Self.doubly()
            // CEILING: An empty shared list holds its reserved node pool and the box that shares it: four allocations.
            Self.record(
                "__ListLinked.init() where Element: Copyable, S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>>.Shared",
                expected: 4
            ) { Benchmark.consume(Doubly()) }
            // CEILING: An empty list holds its reserved node pool: three allocations.
            Self.record(
                "__ListLinked.init() where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>",
                expected: 3
            ) { Benchmark.consume(List<Int>.Doubly()) }
            Self.record(
                "__ListLinked.init(reservingCapacity: Index::Index<Element>.Count) where Element: Copyable, S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>>.Shared",
                expected: 13
            ) {
                do {
                    Benchmark.consume(try Doubly(reservingCapacity: Index<Int>.Count(UInt(4))))
                } catch {
                    Benchmark.consume(0)
                }
            }
            Self.record("__ListLinked.==(_:_:)", expected: 122) { Benchmark.consume(held == other) }
            Self.record("__ListLinked.hash(into:)", expected: 61) {
                var hasher = Hasher()
                held.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
            Self.record("__ListLinked.count", expected: 0) { Benchmark.consume(held.count) }
            Self.record("__ListLinked.isEmpty", expected: 0) { Benchmark.consume(held.isEmpty) }
            Self.record("__ListLinked.capacity", expected: 0) { Benchmark.consume(held.capacity) }
            Self.record("__ListLinked.first", expected: 2) { Benchmark.consume(held.first) }
            Self.record("__ListLinked.last", expected: 13) { Benchmark.consume(held.last) }
            Self.record("__ListLinked.peek(at:_:)", expected: 2) { Benchmark.consume(held.peek(at: .front) { $0 }) }
            Self.record("__ListLinked.peek(at:_:)", expected: 13) { Benchmark.consume(held.peek(at: .back) { $0 }) }
            Self.record("__ListLinked.forEach(_:)", expected: 56) { held.forEach { Benchmark.consume($0) } }
            Self.record("__ListLinked.forEach(from:_:)", expected: 56) {
                held.forEach(from: .back) { Benchmark.consume($0) }
            }
            Self.record("__ListLinked.makeIterator()", expected: 61) { Benchmark.consume(held.makeIterator()) }
            Self.record("__ListLinked.append(_: Element)", expected: 91) {
                list.append(4)
                Benchmark.consume(list.pop(from: .back))
            }
            Self.record("__ListLinked.prepend(_: Element)", expected: 69) {
                list.prepend(0)
                Benchmark.consume(list.pop(from: .front))
            }
            Self.record("__ListLinked.pop(from:)", expected: 36) {
                Benchmark.consume(list.pop(from: .front))
                list.prepend(1)
            }
            Self.record("__ListLinked.pop(from:)", expected: 91) {
                Benchmark.consume(list.pop(from: .back))
                list.append(3)
            }
            Self.record(
                "__ListLinked.reserve(minimum: Index::Index<Element>.Count) where Element: Copyable, S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>>.Shared, S.Element == Buffer<Element>.Node<N>, S: Store.Generational.`Protocol`",
                expected: 0
            ) {
                do {
                    try list.reserve(minimum: Index<Int>.Count(UInt(4)))
                } catch {
                    Benchmark.consume(0)
                }
            }
            Self.record("__ListLinked.drain(while:into:)", expected: 142) {
                list.append(4)
                list.drain(while: { $0 == 1 }, into: { Benchmark.consume($0) })
                list.prepend(1)
                Benchmark.consume(list.pop(from: .back))
            }
            Self.record("__ListLinked.removeAll()", expected: 65) {
                list.removeAll()
                list.append(1)
            }
        }

        @Test
        func `List Linked move-only column calls`() throws {
            var list = try List<Int>.Doubly(reservingCapacity: Index<Int>.Count(UInt(8)))
            list.append(1)
            Self.record(
                "__ListLinked.init(reservingCapacity: Index::Index<Element>.Count) where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>",
                expected: 3
            ) {
                do {
                    Benchmark.consume(try List<Int>.Doubly(reservingCapacity: Index<Int>.Count(UInt(4))))
                } catch {
                    Benchmark.consume(0)
                }
            }
            Self.record(
                "__ListLinked.append(_: Element) where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>, S.Element == Buffer<Element>.Node<N>, S: Store.Generational.`Protocol`",
                expected: 0
            ) {
                list.append(2)
                Benchmark.consume(list.pop(from: .back))
            }
            Self.record(
                "__ListLinked.prepend(_: Element) where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>, S.Element == Buffer<Element>.Node<N>, S: Store.Generational.`Protocol`",
                expected: 0
            ) {
                list.prepend(0)
                Benchmark.consume(list.pop(from: .front))
            }
            Self.record(
                "__ListLinked.reserve(minimum: Index::Index<Element>.Count) where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>, S.Element == Buffer<Element>.Node<N>, S: Store.Generational.`Protocol`",
                expected: 0
            ) {
                do {
                    try list.reserve(minimum: Index<Int>.Count(UInt(4)))
                } catch {
                    Benchmark.consume(0)
                }
            }
            Self.record(
                "__ListLinked.Bounded.init(capacity: Index::Index<Element>.Count) where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>",
                expected: 3
            ) {
                do throws(List<Int>.Doubly.Bounded.Error) {
                    Benchmark.consume(try List<Int>.Doubly.Bounded(capacity: Index<Int>.Count(UInt(4))))
                } catch {}
            }
        }

        @Test
        func `List Linked bounded calls`() throws {
            let held = try Self.bounded()
            let other = try Self.bounded()
            var list = try Self.bounded()
            Self.record(
                "__ListLinked.Bounded.init(capacity: Index::Index<Element>.Count) where Element: Copyable, S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>>.Shared",
                expected: 13
            ) {
                do throws(Bounded.Error) {
                    Benchmark.consume(try Bounded(capacity: Index<Int>.Count(UInt(4))))
                } catch {}
            }
            Self.record("__ListLinked.Bounded.==(_:_:)", expected: 122) { Benchmark.consume(held == other) }
            Self.record("__ListLinked.Bounded.hash(into:)", expected: 61) {
                var hasher = Hasher()
                held.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
            Self.record("__ListLinked.Bounded.count", expected: 0) { Benchmark.consume(held.count) }
            Self.record("__ListLinked.Bounded.isEmpty", expected: 0) { Benchmark.consume(held.isEmpty) }
            Self.record("__ListLinked.Bounded.isFull", expected: 0) { Benchmark.consume(held.isFull) }
            Self.record("__ListLinked.Bounded.first", expected: 2) { Benchmark.consume(held.first) }
            Self.record("__ListLinked.Bounded.last", expected: 13) { Benchmark.consume(held.last) }
            Self.record("__ListLinked.Bounded.peek(at:_:)", expected: 2) {
                Benchmark.consume(held.peek(at: .front) { $0 })
            }
            Self.record("__ListLinked.Bounded.peek(at:_:)", expected: 13) { Benchmark.consume(held.peek(at: .back) { $0 }) }
            Self.record("__ListLinked.Bounded.forEach(_:)", expected: 56) { held.forEach { Benchmark.consume($0) } }
            Self.record("__ListLinked.Bounded.forEach(from:_:)", expected: 56) {
                held.forEach(from: .back) { Benchmark.consume($0) }
            }
            Self.record("__ListLinked.Bounded.makeIterator()", expected: 61) {
                Benchmark.consume(held.makeIterator())
            }
            Self.record("__ListLinked.Bounded.append(_:)", expected: 91) {
                do throws(Bounded.Error) { try list.append(4) } catch {}
                Benchmark.consume(list.pop(from: .back))
            }
            Self.record("__ListLinked.Bounded.prepend(_:)", expected: 69) {
                do throws(Bounded.Error) { try list.prepend(0) } catch {}
                Benchmark.consume(list.pop(from: .front))
            }
            Self.record("__ListLinked.Bounded.pop(from:)", expected: 36) {
                Benchmark.consume(list.pop(from: .front))
                do throws(Bounded.Error) { try list.prepend(1) } catch {}
            }
            Self.record("__ListLinked.Bounded.pop(from:)", expected: 91) {
                Benchmark.consume(list.pop(from: .back))
                do throws(Bounded.Error) { try list.append(3) } catch {}
            }
            Self.record("__ListLinked.Bounded.removeAll()", expected: 65) {
                list.removeAll()
                do throws(Bounded.Error) { try list.append(1) } catch {}
            }
        }
    }
#endif
