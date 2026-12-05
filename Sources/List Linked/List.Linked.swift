#if BufferLinked
    public import Buffer_Linked
    public import Index

    @_documentation(visibility: public)
    @frozen
    public struct __ListLinked<Element: ~Copyable, S: ~Copyable, let N: Int>: ~Copyable {

        @usableFromInline
        package var _buffer: Buffer<S>.Linked<N>

        @inlinable
        package init(_buffer: consuming Buffer<S>.Linked<N>) {
            self._buffer = _buffer
        }
    }

    extension __ListLinked: Copyable where S: Copyable, Element: ~Copyable {}

    extension __ListLinked: Sendable where S: Sendable, S: ~Copyable, Element: ~Copyable {}

    extension __ListLinked where S: ~Copyable, Element: ~Copyable {

        @inlinable
        public init()
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>> {
            self.init(
                _buffer: Buffer<S>.Linked<N>(
                    minimumCapacity: Index::Index<Element>.Count(UInt(4))
                )
            )
        }

        @inlinable
        public init(reservingCapacity capacity: Index::Index<Element>.Count)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>> {
            precondition(capacity > .zero, "capacity must be positive")
            self.init(_buffer: Buffer<S>.Linked<N>(minimumCapacity: capacity))
        }

        @available(*, deprecated, message: "rewrite: init(reservingCapacity: .init(UInt($0)))")
        @inlinable
        public init(reservingCapacity capacity: Int)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>> {
            self.init(reservingCapacity: Index::Index<Element>.Count(UInt(capacity)))
        }
    }

    extension __ListLinked where S: ~Copyable, Element: ~Copyable {

        @inlinable
        public init()
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>>.Shared,
            Element: Copyable
        {
            self.init(
                _buffer: Buffer<S>.Linked<N>(
                    minimumCapacity: Index::Index<Element>.Count(UInt(4))
                )
            )
        }

        @inlinable
        public init(reservingCapacity capacity: Index::Index<Element>.Count)
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>>.Shared,
            Element: Copyable
        {
            precondition(capacity > .zero, "capacity must be positive")
            self.init(_buffer: Buffer<S>.Linked<N>(minimumCapacity: capacity))
        }

        @available(*, deprecated, message: "rewrite: init(reservingCapacity: .init(UInt($0)))")
        @inlinable
        public init(reservingCapacity capacity: Int)
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>>.Shared,
            Element: Copyable
        {
            self.init(reservingCapacity: Index::Index<Element>.Count(UInt(capacity)))
        }
    }
#endif
