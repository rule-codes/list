# list

Use this package when code is about lists and needs the list namespace List<Element> or a position in one, List<Element>.Index.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/list", branch: "main")`
- `.product(name: "List", package: "list")`
- `.product(name: "List Linked", package: "list")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `List` (library)
- `List Linked` (library)

## Traits

- `BufferLinked`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### List

- `List` (enum)
- `List.Index` (typealias)

### List_Linked

- `List.Doubly` (typealias)
- `List.Linked` (typealias)
- `List.Singly` (typealias)
- `List.Value` (enum)
- `List.Value.Doubly` (typealias)
- `List.Value.Singly` (typealias)
- `__ListLinked` (struct)
- `__ListLinked.Bounded` (struct)
- `__ListLinked.Bounded.Error` (typealias)
- `__ListLinked.Bounded.Peek` (enum)
- `__ListLinked.Bounded.Reversed` (enum)
- `__ListLinked.Error` (typealias)
- `__ListLinked.Peek` (enum)
- `__ListLinked.Reversed` (enum)
- `__ListLinkedError` (enum)
