extension IETF.RFC.`2822`.Mailbox.Parse {
    @frozen public enum Error: Swift::Error, Equatable {
        case empty
        case missingAtSign
        case unterminatedAngleBracket
        case emptyLocalPart
        case emptyDomain
    }
}
