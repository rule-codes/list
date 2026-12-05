#if BufferLinked
    public import Buffer_Linked
    public import Index
    public import List_Linked_Primitive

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
                fatalError(
                    "List.Linked.Bounded.prepend: insertion failed despite capacity check: \(error)"
                )
            }
        }

        @inlinable
        public mutating func append(_ element: consuming Element) throws(__ListLinked.Bounded.Error) {
            guard !isFull else { throw .overflow }
            do throws(Buffer<S>.Linked<N>.Error) {
                try _buffer.insert(element, at: .back)
            } catch {
                fatalError(
                    "List.Linked.Bounded.append: insertion failed despite capacity check: \(error)"
                )
            }
        }

        @inlinable
        @discardableResult
        public mutating func popFirst() -> Element? { _buffer.remove(from: .front) }

        @inlinable
        @discardableResult
        public mutating func popLast() -> Element? { _buffer.remove(from: .back) }

        @inlinable
        public mutating func clear() { _buffer.removeAll() }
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
