import List
import Testing

extension `List Tests` {
    @Suite
    struct `List index values keep the index conformances` {
        @Test
        func `The list index is the element index type`() {
            requireSameType(List<Int>.Index.self, Index<Int>.self)
        }

        @Test
        func `Noncopyable element tags preserve the index value conformances`() {
            requireSameType(List<NoncopyableElement>.Index.self, Index<NoncopyableElement>.self)
            requireIndexConformances(List<NoncopyableElement>.Index.self)

            let index: List<NoncopyableElement>.Index = 3
            let duplicate = copy index
            #expect(duplicate == index)
            #expect(Set([index, duplicate]).count == 1)
        }
    }
}

private final class MutableState {
    var value = 0
}

private struct NoncopyableElement: ~Copyable {
    var state: MutableState
}

private func requireSameType<T>(_: T.Type, _: T.Type) {}

private func requireIndexConformances<T: Copyable & Escapable & Hashable & Comparable & Sendable>(
    _: T.Type
) {}
