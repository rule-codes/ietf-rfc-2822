extension IETF.RFC.`2822`.AddrSpec.Parse {
    @frozen public enum Error: Swift::Error, Equatable {
        case empty
        case missingAtSign
        case emptyLocalPart
        case emptyDomain
    }
}
