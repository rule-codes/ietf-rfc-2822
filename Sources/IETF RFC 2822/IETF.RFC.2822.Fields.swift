public import ASCII
public import ASCII_Grammar
public import Binary
import INCITS_4

extension IETF.RFC.`2822` {

    @frozen public struct Fields {

        public let originationDate: IETF.RFC.`2822`.Timestamp
        public let from: [Mailbox]

        public let sender: Mailbox?
        public let replyTo: [Address]?

        public let to: [Address]?
        public let cc: [Address]?
        public let bcc: [Address]?

        public let messageID: Message.ID?
        public let inReplyTo: [Message.ID]?
        public let references: [Message.ID]?

        public let subject: String?
        public let comments: String?
        public let keywords: [String]?

        public let receivedFields: [Message.Received]
        public let returnPath: Message.Path?

        public let resentFields: [Message.ResentBlock]

        init(
            __unchecked: Void,
            originationDate: IETF.RFC.`2822`.Timestamp,
            from: [Mailbox],
            sender: Mailbox?,
            replyTo: [Address]?,
            to: [Address]?,
            cc: [Address]?,
            bcc: [Address]?,
            messageID: Message.ID?,
            inReplyTo: [Message.ID]?,
            references: [Message.ID]?,
            subject: String?,
            comments: String?,
            keywords: [String]?,
            receivedFields: [Message.Received],
            returnPath: Message.Path?,
            resentFields: [Message.ResentBlock]
        ) {
            self.originationDate = originationDate
            self.from = from
            self.sender = sender
            self.replyTo = replyTo
            self.to = to
            self.cc = cc
            self.bcc = bcc
            self.messageID = messageID
            self.inReplyTo = inReplyTo
            self.references = references
            self.subject = subject
            self.comments = comments
            self.keywords = keywords
            self.receivedFields = receivedFields
            self.returnPath = returnPath
            self.resentFields = resentFields
        }

        public init(
            originationDate: IETF.RFC.`2822`.Timestamp,
            from: [Mailbox],
            sender: Mailbox? = nil,
            replyTo: [Address]? = nil,
            to: [Address]? = nil,
            cc: [Address]? = nil,
            bcc: [Address]? = nil,
            messageID: Message.ID? = nil,
            inReplyTo: [Message.ID]? = nil,
            references: [Message.ID]? = nil,
            subject: String? = nil,
            comments: String? = nil,
            keywords: [String]? = nil,
            receivedFields: [Message.Received] = [],
            returnPath: Message.Path? = nil,
            resentFields: [Message.ResentBlock] = []
        ) throws(Error) {
            guard !from.isEmpty else { throw Error.missingRequiredField("From") }
            if from.count > 1 && sender == nil { throw Error.missingRequiredField("Sender") }
            if let subject { try Self.validateUnstructured(subject, field: "Subject") }
            if let comments { try Self.validateUnstructured(comments, field: "Comments") }
            for keyword in keywords ?? [] {
                try Self.validateUnstructured(keyword, field: "Keywords")
            }
            self.init(
                __unchecked: (),
                originationDate: originationDate,
                from: from,
                sender: sender,
                replyTo: replyTo,
                to: to,
                cc: cc,
                bcc: bcc,
                messageID: messageID,
                inReplyTo: inReplyTo,
                references: references,
                subject: subject,
                comments: comments,
                keywords: keywords,
                receivedFields: receivedFields,
                returnPath: returnPath,
                resentFields: resentFields
            )
        }
    }
}

extension IETF.RFC.`2822`.Fields {

    static func validateUnstructured(_ value: String, field: String) throws(Error) {
        for byte in value.utf8 {
            guard byte < 0x80, byte != 0x7F, byte >= 0x20 || byte == 0x09 else {
                throw Error.invalidFieldFormat(field, value)
            }
        }
    }
}

extension IETF.RFC.`2822`.Fields: ASCII.Serializable, Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ fields: IETF.RFC.`2822`.Fields,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        func name(_ s: String) {
            for code in IETF.RFC.`2822`.codes(s) { buffer.append(code) }
            buffer.append(ASCII.Code.colon)
            buffer.append(ASCII.Code.space)
        }
        func string(_ s: String) { for code in IETF.RFC.`2822`.codes(s) { buffer.append(code) } }
        func crlf() {
            buffer.append(ASCII.Code.cr)
            buffer.append(ASCII.Code.lf)
        }
        func mailboxList(_ list: [IETF.RFC.`2822`.Mailbox]) {
            for (index, mailbox) in list.enumerated() {
                if index > 0 {
                    buffer.append(ASCII.Code.comma)
                    buffer.append(ASCII.Code.space)
                }
                IETF.RFC.`2822`.Mailbox.serialize(mailbox, into: &buffer)
            }
        }
        func addressList(_ list: [IETF.RFC.`2822`.Address]) {
            for (index, address) in list.enumerated() {
                if index > 0 {
                    buffer.append(ASCII.Code.comma)
                    buffer.append(ASCII.Code.space)
                }
                IETF.RFC.`2822`.Address.serialize(address, into: &buffer)
            }
        }
        func idList(_ list: [IETF.RFC.`2822`.Message.ID]) {
            for (index, id) in list.enumerated() {
                if index > 0 { buffer.append(ASCII.Code.space) }
                IETF.RFC.`2822`.Message.ID.serialize(id, into: &buffer)
            }
        }

        if let returnPath = fields.returnPath {
            name("Return-Path")
            IETF.RFC.`2822`.Message.Path.serialize(returnPath, into: &buffer)
            crlf()
        }
        for received in fields.receivedFields {
            name("Received")
            IETF.RFC.`2822`.Message.Received.serialize(received, into: &buffer)
            crlf()
        }
        for block in fields.resentFields {
            IETF.RFC.`2822`.Message.ResentBlock.serialize(block, into: &buffer)
        }
        name("Date")
        IETF.RFC.`2822`.Timestamp.serialize(fields.originationDate, into: &buffer)
        crlf()
        name("From")
        mailboxList(fields.from)
        crlf()
        if let sender = fields.sender {
            name("Sender")
            IETF.RFC.`2822`.Mailbox.serialize(sender, into: &buffer)
            crlf()
        }
        if let replyTo = fields.replyTo {
            name("Reply-To")
            addressList(replyTo)
            crlf()
        }
        if let to = fields.to {
            name("To")
            addressList(to)
            crlf()
        }
        if let cc = fields.cc {
            name("Cc")
            addressList(cc)
            crlf()
        }
        if let bcc = fields.bcc {
            name("Bcc")
            addressList(bcc)
            crlf()
        }
        if let messageID = fields.messageID {
            name("Message-ID")
            IETF.RFC.`2822`.Message.ID.serialize(messageID, into: &buffer)
            crlf()
        }
        if let inReplyTo = fields.inReplyTo {
            name("In-Reply-To")
            idList(inReplyTo)
            crlf()
        }
        if let references = fields.references {
            name("References")
            idList(references)
            crlf()
        }
        if let subject = fields.subject {
            name("Subject")
            string(subject)
            crlf()
        }
        if let comments = fields.comments {
            name("Comments")
            string(comments)
            crlf()
        }
        if let keywords = fields.keywords {
            name("Keywords")
            string(keywords.joined(separator: ", "))
            crlf()
        }
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ fields: IETF.RFC.`2822`.Fields,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        func name(_ s: String) {
            for byte in s.utf8 { buffer.append(Byte(byte)) }
            buffer.append(ASCII.Code.colon.byte)
            buffer.append(ASCII.Code.space.byte)
        }
        func string(_ s: String) { for byte in s.utf8 { buffer.append(Byte(byte)) } }
        func crlf() {
            buffer.append(ASCII.Code.cr.byte)
            buffer.append(ASCII.Code.lf.byte)
        }
        func mailboxList(_ list: [IETF.RFC.`2822`.Mailbox]) {
            for (index, mailbox) in list.enumerated() {
                if index > 0 {
                    buffer.append(ASCII.Code.comma.byte)
                    buffer.append(ASCII.Code.space.byte)
                }
                IETF.RFC.`2822`.Mailbox.serialize(mailbox, into: &buffer)
            }
        }
        func addressList(_ list: [IETF.RFC.`2822`.Address]) {
            for (index, address) in list.enumerated() {
                if index > 0 {
                    buffer.append(ASCII.Code.comma.byte)
                    buffer.append(ASCII.Code.space.byte)
                }
                IETF.RFC.`2822`.Address.serialize(address, into: &buffer)
            }
        }
        func idList(_ list: [IETF.RFC.`2822`.Message.ID]) {
            for (index, id) in list.enumerated() {
                if index > 0 { buffer.append(ASCII.Code.space.byte) }
                IETF.RFC.`2822`.Message.ID.serialize(id, into: &buffer)
            }
        }

        if let returnPath = fields.returnPath {
            name("Return-Path")
            IETF.RFC.`2822`.Message.Path.serialize(returnPath, into: &buffer)
            crlf()
        }
        for received in fields.receivedFields {
            name("Received")
            IETF.RFC.`2822`.Message.Received.serialize(received, into: &buffer)
            crlf()
        }
        for block in fields.resentFields {
            IETF.RFC.`2822`.Message.ResentBlock.serialize(block, into: &buffer)
        }
        name("Date")
        IETF.RFC.`2822`.Timestamp.serialize(fields.originationDate, into: &buffer)
        crlf()
        name("From")
        mailboxList(fields.from)
        crlf()
        if let sender = fields.sender {
            name("Sender")
            IETF.RFC.`2822`.Mailbox.serialize(sender, into: &buffer)
            crlf()
        }
        if let replyTo = fields.replyTo {
            name("Reply-To")
            addressList(replyTo)
            crlf()
        }
        if let to = fields.to {
            name("To")
            addressList(to)
            crlf()
        }
        if let cc = fields.cc {
            name("Cc")
            addressList(cc)
            crlf()
        }
        if let bcc = fields.bcc {
            name("Bcc")
            addressList(bcc)
            crlf()
        }
        if let messageID = fields.messageID {
            name("Message-ID")
            IETF.RFC.`2822`.Message.ID.serialize(messageID, into: &buffer)
            crlf()
        }
        if let inReplyTo = fields.inReplyTo {
            name("In-Reply-To")
            idList(inReplyTo)
            crlf()
        }
        if let references = fields.references {
            name("References")
            idList(references)
            crlf()
        }
        if let subject = fields.subject {
            name("Subject")
            string(subject)
            crlf()
        }
        if let comments = fields.comments {
            name("Comments")
            string(comments)
            crlf()
        }
        if let keywords = fields.keywords {
            name("Keywords")
            string(keywords.joined(separator: ", "))
            crlf()
        }
    }
}

extension IETF.RFC.`2822`.Fields: ASCII.Parseable {

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard !bytes.isEmpty else { throw Error.empty }

        let codeArray: [ASCII.Code]
        do throws(ASCII.Code.Error) {
            codeArray = try bytes.map { byte throws(ASCII.Code.Error) in try ASCII.Code(byte) }
        } catch {
            throw Error.invalidFieldFormat("", String(decoding: bytes, as: UTF8.self))
        }

        func addresses(_ codes: ArraySlice<ASCII.Code>) throws(Error) -> [IETF.RFC.`2822`.Address]? {
            do throws(IETF.RFC.`2822`.Address.Error) {
                let addresses = try IETF.RFC.`2822`.Address.list(codes)
                return addresses.isEmpty ? nil : addresses
            } catch {
                throw Error.invalidAddress(error)
            }
        }

        func identifiers(_ codes: ArraySlice<ASCII.Code>) throws(Error) -> [IETF.RFC.`2822`.Message.ID]? {
            do throws(IETF.RFC.`2822`.Message.ID.Error) {
                let identifiers = try IETF.RFC.`2822`.Message.ID.list(codes)
                return identifiers.isEmpty ? nil : identifiers
            } catch {
                throw Error.invalidMessageID(error)
            }
        }

        var headers: [(name: String, value: [ASCII.Code])] = []
        var currentLine: [ASCII.Code] = []

        func closeLine() {
            if let colon = currentLine.firstIndex(of: ASCII.Code.colon) {
                headers.append(
                    (
                        name: String(ascii: IETF.RFC.`2822`.trimmed(currentLine[..<colon])).lowercased(),
                        value: Array(IETF.RFC.`2822`.trimmed(currentLine[colon...].dropFirst()))
                    )
                )
            }
            currentLine = []
        }

        var rest = codeArray[...]
        while let code = rest.popFirst() {
            if code == ASCII.Code.lf || (code == ASCII.Code.cr && rest.first == ASCII.Code.lf) {
                if code == ASCII.Code.cr { rest = rest.dropFirst() }
                if let next = rest.first, IETF.RFC.`2822`.isBlank(next) {
                    currentLine.append(ASCII.Code.space)
                    rest = rest.dropFirst()
                } else {
                    closeLine()
                }
            } else {
                currentLine.append(code)
            }
        }
        closeLine()

        var date: IETF.RFC.`2822`.Timestamp?
        var from: [IETF.RFC.`2822`.Mailbox] = []
        var sender: IETF.RFC.`2822`.Mailbox?
        var replyTo: [IETF.RFC.`2822`.Address]?
        var to: [IETF.RFC.`2822`.Address]?
        var cc: [IETF.RFC.`2822`.Address]?
        var bcc: [IETF.RFC.`2822`.Address]?
        var messageID: IETF.RFC.`2822`.Message.ID?
        var inReplyTo: [IETF.RFC.`2822`.Message.ID]?
        var references: [IETF.RFC.`2822`.Message.ID]?
        var subject: String?
        var comments: String?
        var keywords: [String]?
        var receivedFields: [IETF.RFC.`2822`.Message.Received] = []
        var returnPath: IETF.RFC.`2822`.Message.Path?
        var resentFields: [IETF.RFC.`2822`.Message.ResentBlock] = []

        let resentFieldNames: [String: String] = [
            "resent-date": "Resent-Date",
            "resent-from": "Resent-From",
            "resent-sender": "Resent-Sender",
            "resent-to": "Resent-To",
            "resent-cc": "Resent-Cc",
            "resent-bcc": "Resent-Bcc",
            "resent-message-id": "Resent-Message-ID",
        ]
        let originationFieldNames: Set<String> = [
            "date", "from", "sender", "reply-to", "to", "cc", "bcc",
            "message-id", "in-reply-to", "references", "subject", "comments", "keywords",
        ]

        var resentLines: [ASCII.Code] = []
        var resentNamesInBlock: Set<String> = []
        var awaitingReceived = false
        var inOrigination = false

        func closeResentBlock() throws(Error) {
            guard !resentLines.isEmpty else { return }
            do throws(IETF.RFC.`2822`.Message.ResentBlock.Error) {
                resentFields.append(try IETF.RFC.`2822`.Message.ResentBlock(ascii: resentLines.lazy.map { $0.byte }))
            } catch {
                throw Error.invalidResentBlock(error)
            }
            resentLines = []
            resentNamesInBlock = []
        }

        for (fieldName, valueCodes) in headers {
            let valueBytes = valueCodes.lazy.map { $0.byte }

            if awaitingReceived
                && (resentFieldNames[fieldName] != nil || originationFieldNames.contains(fieldName))
            {
                throw Error.misplacedField("Return-Path")
            }

            if fieldName == "return-path" {
                guard !inOrigination && returnPath == nil else {
                    throw Error.misplacedField("Return-Path")
                }
                do throws(IETF.RFC.`2822`.Message.Path.Error) {
                    returnPath = try IETF.RFC.`2822`.Message.Path(ascii: valueBytes)
                } catch {
                    throw Error.invalidReturnPath(error)
                }
                awaitingReceived = true
                continue
            }

            if fieldName == "received" {
                guard !inOrigination else { throw Error.misplacedField("Received") }
                try closeResentBlock()
                do throws(IETF.RFC.`2822`.Message.Received.Error) {
                    receivedFields.append(try IETF.RFC.`2822`.Message.Received(ascii: valueBytes))
                } catch {
                    throw Error.invalidReceived(error)
                }
                awaitingReceived = false
                continue
            }

            if let resentFieldName = resentFieldNames[fieldName] {
                guard !inOrigination else { throw Error.misplacedField(resentFieldName) }
                if resentNamesInBlock.contains(fieldName) { try closeResentBlock() }
                resentNamesInBlock.insert(fieldName)
                resentLines.append(contentsOf: IETF.RFC.`2822`.codes(resentFieldName))
                resentLines.append(ASCII.Code.colon)
                resentLines.append(contentsOf: valueCodes)
                resentLines.append(ASCII.Code.lf)
                continue
            }

            if originationFieldNames.contains(fieldName) { inOrigination = true }

            switch fieldName {
            case "date":
                do throws(IETF.RFC.`2822`.Timestamp.Error) {
                    date = try IETF.RFC.`2822`.Timestamp(ascii: valueBytes)
                } catch {
                    throw Error.invalidFieldFormat("Date", String(ascii: valueCodes))
                }

            case "from":
                do throws(IETF.RFC.`2822`.Mailbox.Error) {
                    from += try IETF.RFC.`2822`.Mailbox.list(valueCodes[...])
                } catch {
                    throw Error.invalidMailbox(error)
                }

            case "sender":
                do throws(IETF.RFC.`2822`.Mailbox.Error) {
                    sender = try IETF.RFC.`2822`.Mailbox(ascii: valueBytes)
                } catch {
                    throw Error.invalidMailbox(error)
                }

            case "reply-to": replyTo = try addresses(valueCodes[...])
            case "to": to = try addresses(valueCodes[...])
            case "cc": cc = try addresses(valueCodes[...])
            case "bcc": bcc = try addresses(valueCodes[...])

            case "message-id":
                do throws(IETF.RFC.`2822`.Message.ID.Error) {
                    messageID = try IETF.RFC.`2822`.Message.ID(ascii: valueBytes)
                } catch {
                    throw Error.invalidMessageID(error)
                }

            case "in-reply-to": inReplyTo = try identifiers(valueCodes[...])
            case "references": references = try identifiers(valueCodes[...])
            case "subject": subject = String(ascii: valueCodes)
            case "comments": comments = String(ascii: valueCodes)

            case "keywords":
                keywords = IETF.RFC.`2822`.split(valueCodes[...], at: ASCII.Code.comma).map {
                    String(ascii: IETF.RFC.`2822`.trimmed($0))
                }

            default:
                break
            }
        }

        try closeResentBlock()
        if awaitingReceived { throw Error.misplacedField("Return-Path") }

        guard let originationDate = date else {
            throw Error.missingRequiredField("Date")
        }
        guard !from.isEmpty else {
            throw Error.missingRequiredField("From")
        }

        try self.init(
            originationDate: originationDate,
            from: from,
            sender: sender,
            replyTo: replyTo,
            to: to,
            cc: cc,
            bcc: bcc,
            messageID: messageID,
            inReplyTo: inReplyTo,
            references: references,
            subject: subject,
            comments: comments,
            keywords: keywords,
            receivedFields: receivedFields,
            returnPath: returnPath,
            resentFields: resentFields
        )
    }
}

extension IETF.RFC.`2822`.Fields: Swift::RawRepresentable {

    public var rawValue: String { description }

    public init?(rawValue: String) {
        do throws(IETF.RFC.`2822`.Fields.Error) {
            try self.init(ascii: rawValue.utf8.lazy.map { Byte($0) })
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`2822`.Fields: CustomStringConvertible {

    public var description: String {
        var out: [Byte] = []
        IETF.RFC.`2822`.Fields.serialize(self, into: &out)
        return String(decoding: out, as: UTF8.self)
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`2822`.Fields: Codable {}
#endif

extension IETF.RFC.`2822`.Fields: Swift.Equatable {}
extension IETF.RFC.`2822`.Fields: Swift.Hashable {}
