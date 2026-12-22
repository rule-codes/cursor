# cursor

Use this package when you iterate input and need to back up: a parser or scanner that tries one reading, rewinds to a saved position and tries another.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/cursor", branch: "main")`
- `.product(name: "Cursor", package: "cursor")`

## Products

- `Cursor` (library)

## Traits

- `Collection`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Cursor

- `ArraySlice.Failure` (typealias)
- `Cursor` (enum)
- `Cursor.Collection` (struct)
- `Cursor.Collection.Checkpoint` (typealias)
- `Cursor.Collection.Element` (typealias)
- `Cursor.Collection.Error` (enum)
- `Cursor.Collection.Failure` (typealias)
- `Cursor.Protocol` (protocol)
- `Substring.Failure` (typealias)
