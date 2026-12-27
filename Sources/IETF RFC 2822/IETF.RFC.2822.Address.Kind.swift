extension IETF.RFC.`2822`.Address {
    @frozen public enum Kind: Hashable {
        case mailbox(IETF.RFC.`2822`.Mailbox)
        case group(String, [IETF.RFC.`2822`.Mailbox])
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`2822`.Address.Kind {
        private enum CodingKeys: String, CodingKey {
            case mailbox
            case group
        }

        fileprivate struct Lone {
            let mailbox: IETF.RFC.`2822`.Mailbox
        }

        fileprivate struct Group {
            let displayName: String
            let members: [IETF.RFC.`2822`.Mailbox]
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            if container.contains(.mailbox) {
                self = .mailbox(try container.decode(Lone.self, forKey: .mailbox).mailbox)
            } else {
                let group = try container.decode(Group.self, forKey: .group)
                try IETF.RFC.`2822`.Mailbox.validateDisplayName(group.displayName)
                self = .group(group.displayName, group.members)
            }
        }
    }
#endif

#if !hasFeature(Embedded)
    extension IETF.RFC.`2822`.Address.Kind: Codable {}
#endif

#if !hasFeature(Embedded)
    extension IETF.RFC.`2822`.Address.Kind.Lone: Decodable {
        private enum CodingKeys: String, CodingKey {
            case mailbox = "_0"
        }
    }

    extension IETF.RFC.`2822`.Address.Kind.Group: Decodable {
        private enum CodingKeys: String, CodingKey {
            case displayName = "_0"
            case members = "_1"
        }
    }
#endif
