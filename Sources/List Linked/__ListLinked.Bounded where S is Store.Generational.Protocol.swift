#if BufferLinked
    public import Buffer_Linked
    public import Index

    extension __ListLinked.Bounded: Equatable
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

    extension __ListLinked.Bounded: Hashable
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

    extension __ListLinked.Bounded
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

    extension __ListLinked.Bounded: Swift::Sequence
    where
        S: Copyable,
        Element: Copyable,
        S: Store.Generational.`Protocol`,
        S.Element == Buffer<Element>.Node<N>
    {}

    extension __ListLinked.Bounded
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
        public var isFull: Bool { _buffer.isFull }
    }

    extension __ListLinked.Bounded
    where
        Element: ~Copyable,
        S: ~Copyable,
        S: Store.Generational.`Protocol`,
        S.Element == Buffer<Element>.Node<N>
    {

        @inlinable
        public mutating func prepend(_ element: consuming Element) throws(__ListLinked.Bounded.Error) {
            guard !isFull else { throw .overflow }
            do throws(Buffer<S>.Linked<N>.Error) {
                try _buffer.insert(element, at: .front)
            } catch {
                throw .overflow
            }
        }

        @inlinable
        public mutating func append(_ element: consuming Element) throws(__ListLinked.Bounded.Error) {
            guard !isFull else { throw .overflow }
            do throws(Buffer<S>.Linked<N>.Error) {
                try _buffer.insert(element, at: .back)
            } catch {
                throw .overflow
            }
        }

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

    extension __ListLinked.Bounded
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

    extension __ListLinked.Bounded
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
    }
#endif
