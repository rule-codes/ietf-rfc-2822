extension IETF.RFC.`2822`.AddrSpec.Parse {
    @frozen public enum Error: Swift::Error, Sendable, Equatable {
        case empty
        case missingAtSign
        case emptyLocalPart
        case emptyDomain
    }
}
