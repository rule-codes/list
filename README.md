# list

Use this package when code is about lists and needs the list namespace `List<Element>` or a position in one, `List<Element>.Index`. A list index is the element-tagged `Index::Index<Element>` from swift-index under a list-specific name, not a separate type, so values move freely between the two spellings. Code that is not specifically about lists should depend on swift-index and use `Index::Index<Element>` directly.
