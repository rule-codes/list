#if BufferLinked
    public import Buffer_Linked
    public import List

    extension List where Element: ~Copyable {

        public typealias Linked<S: ~Copyable, let N: Int> = __ListLinked<Element, S, N>

        public typealias Doubly =
            __ListLinked<
                Element, Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<2>>, 2
            >

        public typealias Singly =
            __ListLinked<
                Element, Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<1>>, 1
            >
    }

    extension List where Element: Copyable {

        public enum Value {}
    }

    extension List.Value where Element: Copyable {

        public typealias Doubly =
            __ListLinked<
                Element,
                Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<2>>>.Shared,
                2
            >

        public typealias Singly =
            __ListLinked<
                Element,
                Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<1>>>.Shared,
                1
            >
    }
#endif
