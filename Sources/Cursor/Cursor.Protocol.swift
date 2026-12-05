public import Checkpoint
public import Iterator

extension Cursor {

    public protocol `Protocol`<Element, Failure>: Iterator.`Protocol`, Checkpoint.`Protocol`, ~Copyable,
        ~Escapable
    where Checkpoint: Equatable, Element: ~Copyable & ~Escapable {}
}
