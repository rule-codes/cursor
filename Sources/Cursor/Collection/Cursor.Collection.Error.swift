#if Collection
    public import Cardinal

    extension Cursor.Collection {
        @frozen public enum Error: Swift::Error, Equatable {
            case empty
            case insufficientElements(requested: Cardinal, available: Cardinal)
            case invalidOffset(Cardinal)
        }
    }
#endif
