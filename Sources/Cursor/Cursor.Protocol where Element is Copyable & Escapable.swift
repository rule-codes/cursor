extension Cursor.`Protocol`
where Self: ~Copyable & ~Escapable, Element: Copyable & Escapable {

    @inlinable
    public mutating func take(while predicate: (Element) -> Bool) throws(Failure) -> [Element] {
        var elements: [Element] = []
        while true {
            let mark = checkpoint
            guard let element = try next(), predicate(element) else {
                seek(to: mark)
                return elements
            }
            elements.append(element)
        }
    }
}
