#if BufferLinked
    public import Buffer_Linked
    public import Index

    extension __ListLinked where Element: ~Copyable, S: ~Copyable {

        @frozen
        public struct Bounded: ~Copyable {

            @usableFromInline
            package var _buffer: Buffer<S>.Linked<N>

            public let capacity: Index::Index<Element>.Count

            @inlinable
            package init(
                _buffer: consuming Buffer<S>.Linked<N>,
                capacity: Index::Index<Element>.Count
            ) {
                self._buffer = _buffer
                self.capacity = capacity
            }
        }
    }

    extension __ListLinked.Bounded: Copyable where S: Copyable, Element: ~Copyable {}

    extension __ListLinked.Bounded: Sendable
    where S: Sendable, S: ~Copyable, Element: ~Copyable {}

    extension __ListLinked.Bounded where S: ~Copyable, Element: ~Copyable {

        @inlinable
        public init(capacity: Index::Index<Element>.Count) throws(__ListLinked.Bounded.Error)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>> {
            guard capacity > .zero else { throw .invalidCapacity }
            let buffer: Buffer<S>.Linked<N>
            do throws(Buffer<S>.Linked<N>.Error) {
                buffer = try .init(minimumCapacity: capacity)
            } catch {
                throw .overflow
            }
            self.init(_buffer: buffer, capacity: capacity)
        }

        @inlinable
        public init(capacity: Index::Index<Element>.Count) throws(__ListLinked.Bounded.Error)
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>>.Shared,
            Element: Copyable
        {
            guard capacity > .zero else { throw .invalidCapacity }
            let buffer: Buffer<S>.Linked<N>
            do throws(Buffer<S>.Linked<N>.Error) {
                buffer = try .init(minimumCapacity: capacity)
            } catch {
                throw .overflow
            }
            self.init(_buffer: buffer, capacity: capacity)
        }
    }
#endif
