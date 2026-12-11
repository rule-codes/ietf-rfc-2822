extension IETF.RFC.`2822`.Timestamp {

    @frozen public enum Zone: Sendable, Hashable {
        case offset(minutes: Int)
        case unknown
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`2822`.Timestamp.Zone: Codable {}
#endif
