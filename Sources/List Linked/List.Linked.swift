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
            self.init(_buffer: Buffer<S>.Linked<N>())
        }

        @inlinable
        public init(reservingCapacity capacity: Index::Index<Element>.Count) throws(Self.Error)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>> {
            let buffer: Buffer<S>.Linked<N>
            do throws(Buffer<S>.Linked<N>.Error) {
                buffer = try .init(minimumCapacity: capacity)
            } catch {
                throw .overflow
            }
            self.init(_buffer: buffer)
        }
    }

    extension __ListLinked where S: ~Copyable, Element: ~Copyable {

        @inlinable
        public init()
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>>.Shared,
            Element: Copyable
        {
            self.init(_buffer: Buffer<S>.Linked<N>())
        }

        @inlinable
        public init(reservingCapacity capacity: Index::Index<Element>.Count) throws(Self.Error)
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<N>>>.Shared,
            Element: Copyable
        {
            let buffer: Buffer<S>.Linked<N>
            do throws(Buffer<S>.Linked<N>.Error) {
                buffer = try .init(minimumCapacity: capacity)
            } catch {
                throw .overflow
            }
            self.init(_buffer: buffer)
        }
    }
#endif
