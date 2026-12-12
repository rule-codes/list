#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Index
    import List
    import List_Linked
    import Testing

    extension Allocations {
        typealias Doubly = List<Int>.Value.Doubly
        typealias Bounded = List<Int>.Value.Doubly.Bounded

        static func doubly() -> Doubly {
            var list = Doubly(reservingCapacity: Index<Int>.Count(UInt(8)))
            list.append(1)
            list.append(2)
            list.append(3)
            return list
        }

        static func bounded() -> Bounded? {
            guard var list = try? Bounded(capacity: Index<Int>.Count(UInt(8))) else { return nil }
            try? list.append(1)
            try? list.append(2)
            try? list.append(3)
            return list
        }

        @Test
        func `List Linked unbounded calls`() {
            let held = Self.doubly()
            let other = Self.doubly()
            var list = Self.doubly()
            Self.record("__ListLinked.init()", expected: 13) { Benchmark.consume(Doubly()) }
            Self.record("__ListLinked.init(reservingCapacity:)", expected: 13) {
                Benchmark.consume(Doubly(reservingCapacity: Index<Int>.Count(UInt(4))))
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
            Self.record("__ListLinked.peekFront(_:)", expected: 2) { Benchmark.consume(held.peekFront { $0 }) }
            Self.record("__ListLinked.peekBack(_:)", expected: 13) { Benchmark.consume(held.peekBack { $0 }) }
            Self.record("__ListLinked.forEach(_:)", expected: 56) { held.forEach { Benchmark.consume($0) } }
            Self.record("__ListLinked.forEachReversed(_:)", expected: 56) {
                held.forEachReversed { Benchmark.consume($0) }
            }
            Self.record("__ListLinked.makeIterator()", expected: 61) { Benchmark.consume(held.makeIterator()) }
            Self.record("__ListLinked.append(_:)", expected: 91) {
                list.append(4)
                Benchmark.consume(list.popLast())
            }
            Self.record("__ListLinked.prepend(_:)", expected: 69) {
                list.prepend(0)
                Benchmark.consume(list.popFirst())
            }
            Self.record("__ListLinked.popFirst()", expected: 36) {
                Benchmark.consume(list.popFirst())
                list.prepend(1)
            }
            Self.record("__ListLinked.popLast()", expected: 91) {
                Benchmark.consume(list.popLast())
                list.append(3)
            }
            Self.record("__ListLinked.reserve(minimum:)", expected: 0) {
                list.reserve(minimum: Index<Int>.Count(UInt(4)))
            }
            Self.record("__ListLinked.drain(while:into:)", expected: 142) {
                list.append(4)
                list.drain(while: { $0 == 1 }, into: { Benchmark.consume($0) })
                list.prepend(1)
                Benchmark.consume(list.popLast())
            }
            Self.record("__ListLinked.removeAll()", expected: 65) {
                list.removeAll()
                list.append(1)
            }
        }

        @Test
        func `List Linked bounded calls`() {
            let held = Self.bounded()!
            let other = Self.bounded()!
            var list = Self.bounded()!
            Self.record("__ListLinked.Bounded.init(capacity:)", expected: 13) {
                Benchmark.consume(try? Bounded(capacity: Index<Int>.Count(UInt(4))))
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
            Self.record("__ListLinked.Bounded.peekFront(_:)", expected: 2) {
                Benchmark.consume(held.peekFront { $0 })
            }
            Self.record("__ListLinked.Bounded.peekBack(_:)", expected: 13) { Benchmark.consume(held.peekBack { $0 }) }
            Self.record("__ListLinked.Bounded.forEach(_:)", expected: 56) { held.forEach { Benchmark.consume($0) } }
            Self.record("__ListLinked.Bounded.forEachReversed(_:)", expected: 56) {
                held.forEachReversed { Benchmark.consume($0) }
            }
            Self.record("__ListLinked.Bounded.makeIterator()", expected: 61) {
                Benchmark.consume(held.makeIterator())
            }
            Self.record("__ListLinked.Bounded.append(_:)", expected: 91) {
                try? list.append(4)
                Benchmark.consume(list.popLast())
            }
            Self.record("__ListLinked.Bounded.prepend(_:)", expected: 69) {
                try? list.prepend(0)
                Benchmark.consume(list.popFirst())
            }
            Self.record("__ListLinked.Bounded.popFirst()", expected: 36) {
                Benchmark.consume(list.popFirst())
                try? list.prepend(1)
            }
            Self.record("__ListLinked.Bounded.popLast()", expected: 91) {
                Benchmark.consume(list.popLast())
                try? list.append(3)
            }
            Self.record("__ListLinked.Bounded.removeAll()", expected: 65) {
                list.removeAll()
                try? list.append(1)
            }
        }
    }
#endif
