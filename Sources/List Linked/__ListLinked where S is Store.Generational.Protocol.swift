#if BufferLinked
    public import Buffer_Linked
    public import Index

    extension __ListLinked: Equatable
    where
        S: Copyable,
        Element: Equatable,
        S: Store.Generational.`Protocol`,
        S.Element == Buffer<Element>.Node<N>
    {

        @inlinable
        public static func == (lhs: Self, rhs: Self) -> Bool {
            guard lhs._buffer.count == rhs._buffer.count else { return false }
            var left: [Element] = []
            lhs._buffer.forEach { (element: borrowing Element) in left.append(copy element) }
            var right: [Element] = []
            rhs._buffer.forEach { (element: borrowing Element) in right.append(copy element) }
            return left == right
        }
    }

    extension __ListLinked: Hashable
    where
        S: Copyable,
        Element: Hashable,
        S: Store.Generational.`Protocol`,
        S.Element == Buffer<Element>.Node<N>
    {

        @inlinable
        public func hash(into hasher: inout Hasher) {
            var elements: [Element] = []
            _buffer.forEach { (element: borrowing Element) in elements.append(copy element) }
            hasher.combine(elements)
        }
    }

    extension __ListLinked
    where
        Element: Copyable,
        S: ~Copyable,
        S: Store.Generational.`Protocol`,
        S.Element == Buffer<Element>.Node<N>
    {

        @inlinable
        // swift-linter:disable:next compound identifier
        // REASON: The name Swift.Sequence requires; the Sequence conformance below takes this as its witness, and it is
        // declared here, where S may be ~Copyable, so a noncopyable list can make an iterator too.
        public func makeIterator() -> [Element].Iterator { _buffer.makeIterator() }
    }

    extension __ListLinked: Swift::Sequence
    where
        S: Copyable,
        Element: Copyable,
        S: Store.Generational.`Protocol`,
        S.Element == Buffer<Element>.Node<N>
    {}

    extension __ListLinked
    where
        Element: ~Copyable,
        S: ~Copyable,
        S: Store.Generational.`Protocol`,
        S.Element == Buffer<Element>.Node<N>
    {

        @inlinable
        public var count: Index::Index<Element>.Count {
            Index::Index<Element>.Count(UInt(_buffer.count))
        }

        @inlinable
        public var isEmpty: Bool { _buffer.isEmpty }

        @inlinable
        public var capacity: Index::Index<Element>.Count {
            Index::Index<Element>.Count(UInt(_buffer.capacity))
        }
    }

    extension __ListLinked
    where
        Element: ~Copyable,
        S: ~Copyable,
        S: Store.Generational.`Protocol`,
        S.Element == Buffer<Element>.Node<N>
    {

        @inlinable
        public mutating func prepend(_ element: consuming Element)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>> {
            if _buffer.isFull { _buffer.reserve(minimum: .init(UInt(_buffer.count + 1))) }
            do throws(Buffer<S>.Linked<N>.Error) {
                try _buffer.insert(element, at: .front)
            } catch {
                // swift-linter:disable:next fatal error outside tests
                // REASON: Unreachable: the buffer was grown to hold one more element just above, and Buffer.Linked
                // on buffer's main has no insert that grows. The trap stays until it has one.
                fatalError("List.Linked.prepend: insertion failed after capacity ensured: \(error)")
            }
        }

        @inlinable
        public mutating func append(_ element: consuming Element)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>> {
            if _buffer.isFull { _buffer.reserve(minimum: .init(UInt(_buffer.count + 1))) }
            do throws(Buffer<S>.Linked<N>.Error) {
                try _buffer.insert(element, at: .back)
            } catch {
                // swift-linter:disable:next fatal error outside tests
                // REASON: Unreachable: the buffer was grown to hold one more element just above, and Buffer.Linked
                // on buffer's main has no insert that grows. The trap stays until it has one.
                fatalError("List.Linked.append: insertion failed after capacity ensured: \(error)")
            }
        }

        /// Makes room for at least `minimum` elements.
        @inlinable
        public mutating func reserve(minimum: Index::Index<Element>.Count)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>> {
            _buffer.reserve(minimum: minimum)
        }

        @available(*, deprecated, message: "rewrite: reserve(minimum: .init(UInt($0)))")
        @inlinable
        public mutating func reserve(_ minimumCapacity: Int)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>> {
            reserve(minimum: Index::Index<Element>.Count(UInt(minimumCapacity)))
        }
    }

    extension __ListLinked
    where
        Element: Copyable,
        S: ~Copyable,
        S: Store.Generational.`Protocol`,
        S.Element == Buffer<Element>.Node<N>
    {

        @inlinable
        public mutating func prepend(_ element: Element)
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>>.Shared
        {
            if _buffer.isFull { _buffer.reserve(minimum: .init(UInt(_buffer.count + 1))) }
            do throws(Buffer<S>.Linked<N>.Error) {
                try _buffer.insert(element, at: .front)
            } catch {
                // swift-linter:disable:next fatal error outside tests
                // REASON: Unreachable: the buffer was grown to hold one more element just above, and Buffer.Linked
                // on buffer's main has no insert that grows. The trap stays until it has one.
                fatalError("List.Linked.prepend: insertion failed after capacity ensured: \(error)")
            }
        }

        @inlinable
        public mutating func append(_ element: Element)
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>>.Shared
        {
            if _buffer.isFull { _buffer.reserve(minimum: .init(UInt(_buffer.count + 1))) }
            do throws(Buffer<S>.Linked<N>.Error) {
                try _buffer.insert(element, at: .back)
            } catch {
                // swift-linter:disable:next fatal error outside tests
                // REASON: Unreachable: the buffer was grown to hold one more element just above, and Buffer.Linked
                // on buffer's main has no insert that grows. The trap stays until it has one.
                fatalError("List.Linked.append: insertion failed after capacity ensured: \(error)")
            }
        }

        /// Makes room for at least `minimum` elements.
        @inlinable
        public mutating func reserve(minimum: Index::Index<Element>.Count)
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>>.Shared
        {
            _buffer.reserve(minimum: minimum)
        }

        @available(*, deprecated, message: "rewrite: reserve(minimum: .init(UInt($0)))")
        @inlinable
        public mutating func reserve(_ minimumCapacity: Int)
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>>.Shared
        {
            reserve(minimum: Index::Index<Element>.Count(UInt(minimumCapacity)))
        }
    }

    extension __ListLinked
    where
        Element: ~Copyable,
        S: ~Copyable,
        S: Store.Generational.`Protocol`,
        S.Element == Buffer<Element>.Node<N>
    {

        @inlinable
        @discardableResult
        public mutating func popFirst() -> Element? { _buffer.remove(from: .front) }

        @inlinable
        @discardableResult
        public mutating func popLast() -> Element? { _buffer.remove(from: .back) }

        @inlinable
        public mutating func removeAll() { _buffer.removeAll() }

        @available(*, deprecated, renamed: "removeAll()")
        @inlinable
        public mutating func clear() { removeAll() }
    }

    extension __ListLinked
    where
        Element: ~Copyable,
        S: ~Copyable,
        S: Store.Generational.`Protocol`,
        S.Element == Buffer<Element>.Node<N>
    {

        @inlinable
        public func peekFront<R>(_ body: (borrowing Element) -> R) -> R? { _buffer.peek(at: .front, body) }

        @inlinable
        public func peekBack<R>(_ body: (borrowing Element) -> R) -> R? { _buffer.peek(at: .back, body) }

        @inlinable
        public func forEach(_ body: (borrowing Element) -> Void) { _buffer.forEach(body) }

        @inlinable
        public func forEachReversed(_ body: (borrowing Element) -> Void) {
            precondition(N >= 2, "forEachReversed requires N >= 2 (doubly-linked)")
            _buffer.forEach(from: .back, body)
        }
    }

    extension __ListLinked
    where
        Element: Copyable,
        S: ~Copyable,
        S: Store.Generational.`Protocol`,
        S.Element == Buffer<Element>.Node<N>
    {

        @inlinable
        public var first: Element? { _buffer.first() }

        @inlinable
        public var last: Element? { _buffer.last() }

        /// Removes elements from the front while `predicate` holds, and hands each one to `body`.
        @inlinable
        public mutating func drain(
            while predicate: (borrowing Element) -> Bool,
            into body: (consuming Element) -> Void
        ) {
            while let element = first, predicate(element) {
                guard let next = popFirst() else { break }
                body(next)
            }
        }

        @available(*, deprecated, renamed: "drain(while:into:)")
        @inlinable
        public mutating func drain(
            while predicate: (borrowing Element) -> Bool,
            _ body: (consuming Element) -> Void
        ) {
            drain(while: predicate, into: body)
        }
    }
#endif
