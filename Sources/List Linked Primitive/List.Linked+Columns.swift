#if BufferLinked
    public import Buffer_Linked
    public import Index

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
        public init(reservingCapacity capacity: Int)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>> {
            precondition(capacity > 0, "capacity must be positive")
            self.init(
                _buffer: Buffer<S>.Linked<N>(
                    minimumCapacity: Index::Index<Element>.Count(UInt(capacity))
                )
            )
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
        public init(reservingCapacity capacity: Int)
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>>.Shared,
            Element: Copyable
        {
            precondition(capacity > 0, "capacity must be positive")
            self.init(
                _buffer: Buffer<S>.Linked<N>(
                    minimumCapacity: Index::Index<Element>.Count(UInt(capacity))
                )
            )
        }
    }

    extension __ListLinked.Bounded where S: ~Copyable, Element: ~Copyable {

        @inlinable
        public init(capacity: Index::Index<Element>.Count) throws(__ListLinked.Bounded.Error)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>> {
            guard capacity > .zero else { throw .invalidCapacity }
            self.init(_buffer: Buffer<S>.Linked<N>(minimumCapacity: capacity), capacity: capacity)
        }

        @inlinable
        public init(capacity: Index::Index<Element>.Count) throws(__ListLinked.Bounded.Error)
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>>.Shared,
            Element: Copyable
        {
            guard capacity > .zero else { throw .invalidCapacity }
            self.init(_buffer: Buffer<S>.Linked<N>(minimumCapacity: capacity), capacity: capacity)
        }
    }
#endif
