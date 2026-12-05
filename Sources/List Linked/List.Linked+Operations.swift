#if BufferLinked
    public import Buffer_Linked
    public import Index
    public import List_Linked_Primitive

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
                fatalError("List.Linked.append: insertion failed after capacity ensured: \(error)")
            }
        }

        @inlinable
        public mutating func reserve(_ minimumCapacity: Int)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>> {
            _buffer.reserve(minimum: .init(UInt(minimumCapacity)))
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
                fatalError("List.Linked.append: insertion failed after capacity ensured: \(error)")
            }
        }

        @inlinable
        public mutating func reserve(_ minimumCapacity: Int)
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>>.Shared
        {
            _buffer.reserve(minimum: .init(UInt(minimumCapacity)))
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
        public mutating func clear() { _buffer.removeAll() }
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

        @inlinable
        public mutating func drain(
            while predicate: (borrowing Element) -> Bool,
            _ body: (consuming Element) -> Void
        ) {
            while let element = first, predicate(element) {
                guard let next = popFirst() else { break }
                body(next)
            }
        }
    }
#endif
