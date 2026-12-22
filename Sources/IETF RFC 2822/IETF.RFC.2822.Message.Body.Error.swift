extension IETF.RFC.`2822`.Message.Body {

    @frozen public enum Error: Swift::Error, Equatable, CustomStringConvertible {
        case never
    }
}

extension IETF.RFC.`2822`.Message.Body.Error {
    public var description: String {
        "Body parsing never fails"
    }
}
