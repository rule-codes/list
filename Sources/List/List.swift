public import Index

public enum List<Element: ~Copyable> {}

extension List where Element: ~Copyable {

    public typealias Index = Index::Index<Element>
}
