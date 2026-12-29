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
        public func makeIterator() -> [Element].Iterator { _buffer.iterator() }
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
            Index::Index<Element>.Count(_buffer.count.magnitude)
        }

        @inlinable
        public var isEmpty: Bool { _buffer.isEmpty }

        @inlinable
        public var capacity: Index::Index<Element>.Count {
            Index::Index<Element>.Count(_buffer.capacity.magnitude)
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
        public mutating func prepend(_ element: consuming Element) -> Element?
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>> {
            _buffer.push(element, to: .front)
        }

        @inlinable
        @discardableResult
        public mutating func append(_ element: consuming Element) -> Element?
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>> {
            _buffer.push(element, to: .back)
        }

        @inlinable
        public mutating func reserve(minimum: Index::Index<Element>.Count) throws(__ListLinked.Error)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>> {
            do throws(Buffer<S>.Linked<N>.Error) {
                try _buffer.reserve(minimum: minimum)
            } catch {
                throw .overflow
            }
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
        @discardableResult
        public mutating func prepend(_ element: Element) -> Element?
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>>.Shared
        {
            _buffer.push(element, to: .front)
        }

        @inlinable
        @discardableResult
        public mutating func append(_ element: Element) -> Element?
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>>.Shared
        {
            _buffer.push(element, to: .back)
        }

        @inlinable
        public mutating func reserve(minimum: Index::Index<Element>.Count) throws(__ListLinked.Error)
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>>.Shared
        {
            do throws(Buffer<S>.Linked<N>.Error) {
                try _buffer.reserve(minimum: minimum)
            } catch {
                throw .overflow
            }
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
        public mutating func pop(from position: Buffer.Position) -> Element? { _buffer.remove(from: position) }

        @inlinable
        public mutating func removeAll() { _buffer.removeAll() }
    }

    extension __ListLinked
    where
        Element: ~Copyable,
        S: ~Copyable,
        S: Store.Generational.`Protocol`,
        S.Element == Buffer<Element>.Node<N>
    {

        @inlinable
        public func peek<R>(at position: Buffer.Position, _ body: (borrowing Element) -> R) -> R? {
            _buffer.peek(at: position, body)
        }

        @inlinable
        public func forEach(_ body: (borrowing Element) -> Void) { _buffer.forEach(body) }

        @inlinable
        public func forEach(from position: Buffer.Position, _ body: (borrowing Element) -> Void)
        where N == 2 {
            _buffer.forEach(from: position, body)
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
            into body: (consuming Element) -> Void
        ) {
            while let element = first, predicate(element), let next = pop(from: .front) {
                body(next)
            }
        }
    }
#endif
