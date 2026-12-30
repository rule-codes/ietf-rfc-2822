public import ASCII
public import ASCII_Grammar
public import Binary
import INCITS_4

extension IETF.RFC.`2822` {

    @frozen public struct Address {
        public let kind: Kind

        init(__unchecked: Void, kind: Kind) {
            self.kind = kind
        }

        public init(_ kind: Kind) throws(Error) {
            if case .group(let displayName, _) = kind {
                do throws(IETF.RFC.`2822`.Mailbox.Error) {
                    try IETF.RFC.`2822`.Mailbox.validateDisplayName(displayName)
                } catch {
                    throw Error.invalidDisplayName(displayName)
                }
            }
            self.init(__unchecked: (), kind: kind)
        }
    }
}

extension IETF.RFC.`2822`.Address: Hashable {}

extension IETF.RFC.`2822`.Address: ASCII.Serializable, Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ address: IETF.RFC.`2822`.Address,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        switch address.kind {
        case .mailbox(let mailbox):
            IETF.RFC.`2822`.Mailbox.serialize(mailbox, into: &buffer)

        case .group(let displayName, let mailboxes):
            for code in IETF.RFC.`2822`.codes(displayName) { buffer.append(code) }
            buffer.append(ASCII.Code.colon)
            for (index, mailbox) in mailboxes.enumerated() {
                if index > 0 {
                    buffer.append(ASCII.Code.comma)
                    buffer.append(ASCII.Code.space)
                } else {
                    buffer.append(ASCII.Code.space)
                }
                IETF.RFC.`2822`.Mailbox.serialize(mailbox, into: &buffer)
            }
            buffer.append(ASCII.Code.semicolon)
        }
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ address: IETF.RFC.`2822`.Address,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        switch address.kind {
        case .mailbox(let mailbox):
            IETF.RFC.`2822`.Mailbox.serialize(mailbox, into: &buffer)

        case .group(let displayName, let mailboxes):
            for byte in displayName.utf8 { buffer.append(Byte(byte)) }
            buffer.append(ASCII.Code.colon.byte)
            for (index, mailbox) in mailboxes.enumerated() {
                if index > 0 {
                    buffer.append(ASCII.Code.comma.byte)
                    buffer.append(ASCII.Code.space.byte)
                } else {
                    buffer.append(ASCII.Code.space.byte)
                }
                IETF.RFC.`2822`.Mailbox.serialize(mailbox, into: &buffer)
            }
            buffer.append(ASCII.Code.semicolon.byte)
        }
    }
}

extension IETF.RFC.`2822`.Address: ASCII.Parseable {

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard !bytes.isEmpty else { throw Error.empty }

        let codeArray: [ASCII.Code]
        do throws(ASCII.Code.Error) {
            codeArray = try bytes.map { byte throws(ASCII.Code.Error) in try ASCII.Code(byte) }
        } catch {
            throw Error.invalidGroup(String(decoding: bytes, as: UTF8.self))
        }

        var inAngleBracket = false
        var inQuote = false
        var groupName: ArraySlice<ASCII.Code>?
        var afterColon: ArraySlice<ASCII.Code> = []
        var members: ArraySlice<ASCII.Code>?

        var rest = codeArray[...]
        while members == nil, let code = rest.popFirst() {
            if code == ASCII.Code.quotationMark && !inAngleBracket {
                inQuote = !inQuote
            } else if code == ASCII.Code.lessThanSign && !inQuote {
                inAngleBracket = true
            } else if code == ASCII.Code.greaterThanSign && !inQuote {
                inAngleBracket = false
            } else if code == ASCII.Code.colon && !inAngleBracket && !inQuote && groupName == nil {
                groupName = codeArray.dropLast(rest.count).dropLast()
                afterColon = rest
            } else if code == ASCII.Code.semicolon && groupName != nil && !inQuote {
                members = afterColon.dropLast(rest.count).dropLast()
            }
        }

        if let groupName {

            guard let members else {
                throw Error.missingGroupTerminator(String(decoding: bytes, as: UTF8.self))
            }

            var name = IETF.RFC.`2822`.trimmed(groupName)
            if name.first == ASCII.Code.quotationMark && name.last == ASCII.Code.quotationMark {
                name = name.dropFirst().dropLast()
            }

            let mailboxes: [IETF.RFC.`2822`.Mailbox]
            do throws(IETF.RFC.`2822`.Mailbox.Error) {
                mailboxes = try IETF.RFC.`2822`.Mailbox.list(members)
            } catch {
                throw Error.invalidMailbox(error)
            }

            try self.init(.group(String(ascii: name), mailboxes))
        } else {

            do throws(IETF.RFC.`2822`.Mailbox.Error) {
                let mailbox = try IETF.RFC.`2822`.Mailbox(ascii: bytes)
                self.init(__unchecked: (), kind: .mailbox(mailbox))
            } catch {
                throw Error.invalidMailbox(error)
            }
        }
    }
}

extension IETF.RFC.`2822`.Address {

    static func list(_ codes: ArraySlice<ASCII.Code>) throws(Error) -> [Self] {
        var addresses: [Self] = []
        for piece in IETF.RFC.`2822`.split(codes, at: ASCII.Code.comma) {
            let trimmed = IETF.RFC.`2822`.trimmed(piece)
            if !trimmed.isEmpty { addresses.append(try Self(ascii: trimmed.lazy.map({ $0.byte }))) }
        }
        return addresses
    }
}

extension IETF.RFC.`2822`.Address: Swift::RawRepresentable {

    public var rawValue: String { description }

    public init?(rawValue: String) {
        do throws(IETF.RFC.`2822`.Address.Error) {
            try self.init(ascii: rawValue.utf8.lazy.map { Byte($0) })
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`2822`.Address: CustomStringConvertible {

    public var description: String {
        switch kind {
        case .mailbox(let mailbox):
            return mailbox.description

        case .group(let displayName, let mailboxes):
            if mailboxes.isEmpty { return "\(displayName):;" }
            let members = mailboxes.map({ $0.description }).joined(separator: ", ")
            return "\(displayName): \(members);"
        }
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`2822`.Address: Codable {}
#endif
