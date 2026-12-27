import ASCII
import IETF_RFC_2822
import Testing

private typealias Message = IETF.RFC.`2822`.Message

private func octets(_ slice: Collection.Slice.Bounded<UInt8>) -> [UInt8] {
    var index = slice.startIndex
    var octets: [UInt8] = []
    while index < slice.endIndex {
        octets.append(slice[index])
        slice.formIndex(after: &index)
    }
    return octets
}

@Suite
struct `IETF.RFC.2822 Round Trip Tests` {

    @Test
    func `a domain round trips and refuses what is no domain`() throws {
        let domain = try #require(IETF.RFC.`2822`.AddrSpec.Domain(rawValue: "example.com"))
        #expect(domain.rawValue == "example.com")
        #expect(domain.description == "example.com")
        #expect(IETF.RFC.`2822`.AddrSpec.Domain(rawValue: "") == nil)
    }

    @Test(arguments: [#"[a\[b\]c\\]"#, "[\u{1}\u{B}\u{C}\u{E}!^~]"])
    func `a domain literal takes quoted brackets, backslashes and control characters`(_ text: String) throws {
        #expect(try IETF.RFC.`2822`.AddrSpec.Domain(text).value == text)
    }

    @Test(arguments: [#"[a\b]"#, "[a[b]", #"[ab\]"#, "[a b]"])
    func `a domain literal refuses what has to be quoted and is not`(_ text: String) {
        #expect(throws: IETF.RFC.`2822`.AddrSpec.Error.self) {
            _ = try IETF.RFC.`2822`.AddrSpec.Domain(text)
        }
    }

    @Test(arguments: ["<user@example.com>", "<>"])
    func `a return path round trips`(_ text: String) throws {
        let path = try #require(Message.Path(rawValue: text))
        #expect(path.rawValue == text)
        #expect(path.description == text)
        #expect(String(path) == text)
    }

    @Test
    func `a return path without brackets is refused and says why`() {
        #expect(Message.Path(rawValue: "user@example.com") == nil)
        for error in [Message.Path.Error.empty, .missingAngleBrackets("a"), .invalidAddrSpec(.empty)] {
            #expect(error.description.lowercased().contains("path"))
        }
    }

    @Test
    func `a received token is a name and an optional value`() throws {
        let pair = try #require(Message.Received.NameValuePair(rawValue: " by \t host "))
        #expect(pair.name == "by")
        #expect(pair.value == "host")
        #expect(pair.rawValue == "by host")
        #expect(String(pair) == "by host")

        let bare = try #require(Message.Received.NameValuePair(rawValue: "by"))
        #expect(bare.description == "by")
        #expect(Message.Received.NameValuePair(rawValue: "") == nil)
        #expect(Message.Received.NameValuePair(rawValue: " \t ") == nil)
        #expect(Message.Received.NameValuePair(rawValue: "b\u{E9}") == nil)
    }

    @Test
    func `a received field round trips`() throws {
        let text = "from a.example by b.example; Mon, 1 Jan 2024 10:00:00 +0000"
        let received = try #require(Message.Received(rawValue: text))
        #expect(Message.Received(rawValue: received.rawValue) == received)
        #expect(String(received) == received.description)
        #expect(Message.Received(rawValue: "from a.example") == nil)
    }

    @Test
    func `a resent block round trips with every field`() throws {
        let text = [
            "Resent-Date: Mon, 1 Jan 2024 10:00:00 +0000",
            "Resent-From: a@example.com, b@example.com",
            "Resent-Sender: a@example.com",
            "Resent-To: c@example.com, d@example.com",
            "Resent-Cc: e@example.com, f@example.com",
            "Resent-Bcc: g@example.com, h@example.com",
            "Resent-Message-ID: <1@example.com>",
        ].map { "\($0)\r\n" }.joined()
        let block = try #require(Message.ResentBlock(rawValue: text))
        #expect(block.from.count == 2)
        #expect(block.bcc?.count == 2)
        #expect(Message.ResentBlock(rawValue: block.rawValue) == block)
        #expect(block.description.hasSuffix("Resent-Message-ID: <1@example.com>\r\n"))
        #expect(Message.ResentBlock(rawValue: "Resent-From: a@example.com\r\n") == nil)
    }

    @Test(arguments: ["Resent-Cc", "Resent-Bcc"])
    func `a resent block names the field whose address it refuses`(_ field: String) {
        let text = "Resent-Date: Mon, 1 Jan 2024 10:00:00 +0000\r\nResent-From: a@example.com\r\n\(field): nobody\r\n"
        #expect(Message.ResentBlock(rawValue: text) == nil)
    }

    @Test
    func `a body takes any text`() throws {
        let body = try #require(Message.Body(rawValue: "hello"))
        #expect(body.rawValue == "hello")
        #expect(Message.Body.Error.never.description == "Body parsing never fails")
    }

    @Test
    func `each value is written as the text it was read from`() throws {
        let addrSpec = try IETF.RFC.`2822`.AddrSpec(ascii: [Byte](utf8: "a@example.com"))
        let mailbox = try IETF.RFC.`2822`.Mailbox(ascii: [Byte](utf8: "a@example.com"))
        let address = try IETF.RFC.`2822`.Address(ascii: [Byte](utf8: "a@example.com"))
        let id = try Message.ID(idLeft: "1", idRight: "example.com")
        let fields = try IETF.RFC.`2822`.Fields(ascii: [Byte](utf8: "Date: Mon, 1 Jan 2024 10:00:00 +0000\r\nFrom: a@example.com\r\n"))
        let timestamp = try IETF.RFC.`2822`.Timestamp(secondsSinceEpoch: 0)

        #expect(String(addrSpec) == "a@example.com")
        #expect(String(mailbox) == "a@example.com")
        #expect(String(address) == "a@example.com")
        #expect(String(id) == "<1@example.com>")
        #expect(String(fields).contains("From: a@example.com"))
        #expect(String(Message(fields: fields, body: "hi")).hasSuffix("hi"))
        #expect(String(Message.Body("hi")) == "hi")
        #expect(String(timestamp).contains("1970"))
    }

    @Test
    func `a group and a quoted display name are written as they are read`() throws {
        let group = try IETF.RFC.`2822`.Address(ascii: [Byte](utf8: "Team: a@example.com, b@example.com;"))
        #expect(group.description == "Team: a@example.com, b@example.com;")

        let named = try IETF.RFC.`2822`.Mailbox(ascii: [Byte](utf8: #""Doe, John" <a@example.com>"#))
        #expect(named.description == #""Doe, John" <a@example.com>"#)
    }

    @Test(arguments: ["a@[\u{1}]", "a@[192.0.2.1]", "a@[a b]"])
    func `a message id takes a literal of printable characters only`(_ text: String) {
        let right = String(text.dropFirst(2))
        var accepted = false
        do throws(Message.ID.Error) {
            _ = try Message.ID(idLeft: "a", idRight: right)
            accepted = true
        } catch {}
        #expect(accepted == (right == "[192.0.2.1]"))
    }

    @Test
    func `a message id refuses characters outside ASCII`() {
        #expect(throws: Message.ID.Error.invalidIdLeft("\u{E9}")) {
            try Message.ID(idLeft: "\u{E9}", idRight: "example.com")
        }
        #expect(throws: Message.ID.Error.invalidIdRight("\u{E9}")) {
            try Message.ID(idLeft: "a", idRight: "\u{E9}")
        }
    }

    @Test(arguments: [(2000, 29), (1900, 28), (2024, 29), (2023, 28)])
    func `a leap year has its day in February`(year: Int, days: Int) throws {
        let last = try IETF.RFC.`2822`.Timestamp(day: days, month: .february, year: year, hour: 0, minute: 0)
        #expect(last.day == days)
        #expect(throws: IETF.RFC.`2822`.Timestamp.Error.invalidComponent("day", "\(days + 1)")) {
            try IETF.RFC.`2822`.Timestamp(day: days + 1, month: .february, year: year, hour: 0, minute: 0)
        }
    }

    @Test
    func `a time before the epoch falls on the day before`() throws {
        let timestamp = try IETF.RFC.`2822`.Timestamp(secondsSinceEpoch: -1)
        #expect(timestamp.year == 1969)
        #expect(timestamp.month == .december)
        #expect(timestamp.day == 31)
        #expect(timestamp.dayOfWeek == .wednesday)
        #expect(timestamp.second == 59)
        #expect(try IETF.RFC.`2822`.Timestamp(secondsSinceEpoch: -7 * 86_400).dayOfWeek == .thursday)
    }

    @Test
    func `comments around a timestamp are skipped, nested and escaped ones too`() throws {
        let timestamp = try #require(IETF.RFC.`2822`.Timestamp(rawValue: #"(a (nested \) one)) 1 Jan 2024 10:00:00 +0000 (end)"#))
        #expect(timestamp.year == 2024)
    }

    @Test
    func `the address parsers take a prefix of the input and name what is missing`() throws {
        typealias Input = Collection.Slice.Bounded<UInt8>
        let spec = IETF.RFC.`2822`.AddrSpec.Parse<Input>()
        let mailbox = IETF.RFC.`2822`.Mailbox.Parse<Input>()

        var one = Input(Array(#""a\"b"@example.com rest"#.utf8))
        let parsed = try spec.parse(&one)
        #expect(octets(parsed.localPart) == Array(#""a\"b""#.utf8))
        #expect(octets(parsed.domain) == Array("example.com".utf8))
        #expect(octets(one) == Array(" rest".utf8))

        var named = Input(Array("Jo <a@example.com>, b@example.com".utf8))
        let first = try mailbox.parse(&named)
        #expect(first.displayName.map(octets) == Array("Jo ".utf8))
        #expect(octets(first.domain) == Array("example.com".utf8))

        var bare = Input(Array("a@example.com, b@example.com".utf8))
        #expect(try mailbox.parse(&bare).displayName == nil)

        for (text, expected) in [("", IETF.RFC.`2822`.AddrSpec.Parse<Input>.Error.empty), ("@b", .emptyLocalPart), ("a", .missingAtSign), ("a@", .emptyDomain)] {
            var input = Input(Array(text.utf8))
            #expect(throws: expected) { _ = try spec.parse(&input) }
        }
        let refused: [(String, IETF.RFC.`2822`.Mailbox.Parse<Input>.Error)] = [
            ("", .empty), ("a", .missingAtSign), ("@b", .emptyLocalPart), ("a@", .emptyDomain),
            ("<a@b", .unterminatedAngleBracket), ("<a>", .missingAtSign), ("<@b>", .emptyLocalPart), ("<a@>", .emptyDomain),
        ]
        for (text, expected) in refused {
            var input = Input(Array(text.utf8))
            #expect(throws: expected) { _ = try mailbox.parse(&input) }
        }
    }

    @Test
    func `a group takes quoted and bracketed members and a quoted name`() throws {
        let group = try IETF.RFC.`2822`.Address(ascii: [Byte](utf8: #""The Team": "Doe, John" <a@example.com>, Jo <b@example.com>;"#))
        let written = #"The Team: "Doe, John" <a@example.com>, Jo <b@example.com>;"#
        #expect(group.description == written)
    }

    private static let header = "Date: Mon, 1 Jan 2024 10:00:00 +0000\r\nFrom: a@example.com\r\n"

    @Test
    func `reply and reference lists are written in the order read`() throws {
        let text = Self.header + "In-Reply-To: <1@example.com> <2@example.com>\r\nReferences: <3@example.com>\r\n\t<4@example.com>\r\n"
        let fields = try IETF.RFC.`2822`.Fields(ascii: [Byte](utf8: text))
        #expect(fields.inReplyTo?.count == 2)
        #expect(fields.references?.count == 2)

        var codes: [ASCII.Code] = []
        IETF.RFC.`2822`.Fields.serialize(fields, into: &codes)
        var bytes: [Byte] = []
        IETF.RFC.`2822`.Fields.serialize(fields, into: &bytes)
        for written in [String(decoding: codes.map(\.byte), as: UTF8.self), String(decoding: bytes, as: UTF8.self)] {
            #expect(written.contains("In-Reply-To: <1@example.com> <2@example.com>"))
            #expect(written.contains("References: <3@example.com> <4@example.com>"))
        }
    }

    @Test(arguments: ["Reply-To: nobody", "Cc: nobody", "Bcc: nobody", "In-Reply-To: <nobody>", "References: <nobody>"])
    func `a header with a list it cannot read is refused`(_ line: String) {
        #expect(throws: IETF.RFC.`2822`.Fields.Error.self) {
            try IETF.RFC.`2822`.Fields(ascii: [Byte](utf8: Self.header + line + "\r\n"))
        }
    }

    @Test
    func `keywords are read one by one without their spaces`() throws {
        let fields = try IETF.RFC.`2822`.Fields(ascii: [Byte](utf8: Self.header + "Keywords: one , two,three\r\n"))
        #expect(fields.keywords == ["one", "two", "three"])
    }

    @Test(arguments: [" ", "\t"])
    func `a line folded on a bare line feed is one header`(_ fold: String) throws {
        let fields = try IETF.RFC.`2822`.Fields(ascii: [Byte](utf8: Self.header + "Subject: one\n\(fold)two\n"))
        #expect(fields.subject == "one two")
    }

    @Test
    func `a resent address list takes a comma inside quotes and brackets`() throws {
        let text = "Resent-Date: Mon, 1 Jan 2024 10:00:00 +0000\r\nResent-From: \"Doe, John\" <a@example.com>, b@example.com\r\n"
        let block = try #require(Message.ResentBlock(rawValue: text))
        #expect(block.from.count == 2)
    }
}
