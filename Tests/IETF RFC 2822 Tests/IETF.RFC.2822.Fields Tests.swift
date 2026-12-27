import ASCII
import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.Fields Tests` {
    typealias Fields = IETF.RFC.`2822`.Fields

    static let least = "Date: 01 Jan 2024 10:00:00 +0000\r\nFrom: a@b\r\n"
    static let resent = "Resent-Date: 1 Jan 2024 10:00 +0000\r\nResent-From: a@b\r\n"
    static let received = "Received: by a; 1 Jan 2024 10:00 +0000\r\n"

    @Test
    func `every field is written in its place, in octets and in codes`() throws {
        let text = """
            Return-Path: <r@example.com>
            Received: from a.example by b.example; Mon, 01 Jan 2024 10:00:00 +0000
            Resent-Date: Tue, 02 Jan 2024 10:00:00 -0130
            Resent-From: a@example.com, b@example.com
            Resent-Sender: a@example.com
            Resent-To: c@example.com, d@example.com
            Resent-Cc: e@example.com, f@example.com
            Resent-Bcc: g@example.com, h@example.com
            Resent-Message-ID: <1@example.com>
            Date: Mon, 01 Jan 2024 10:00:00 -0000
            From: a@example.com, Jo <b@example.com>
            Sender: a@example.com
            Reply-To: a@example.com, b@example.com
            To: c@example.com, T: d@example.com;
            Cc: e@example.com, f@example.com
            Bcc: g@example.com, h@example.com
            Message-ID: <2@example.com>
            In-Reply-To: <3@example.com> <4@example.com>
            References: <5@example.com> <6@example.com>
            Subject: A subject
            Comments: A comment
            Keywords: one, two

            """.split(separator: "\n", omittingEmptySubsequences: false).joined(separator: "\r\n")
        let fields = try Fields(ascii: [Byte](utf8: text))
        #expect(fields.description == text)
        var codes: [ASCII.Code] = []
        Fields.serialize(fields, into: &codes)
        #expect(String(ascii: codes) == text)
    }

    static let refused: [(String, Fields.Error)] = [
        ("", .empty),
        ("\u{E9}", .invalidFieldFormat("", "\u{E9}")),
        ("From: a@b", .missingRequiredField("Date")),
        ("Date: x", .invalidFieldFormat("Date", "x")),
        ("From: a", .invalidMailbox(.invalidAddrSpec(.missingAtSign("a")))),
        ("Sender: a", .invalidMailbox(.invalidAddrSpec(.missingAtSign("a")))),
        ("To: a", .invalidAddress(.invalidMailbox(.invalidAddrSpec(.missingAtSign("a"))))),
        ("Message-ID: <a>", .invalidMessageID(.missingAtSign("<a>"))),
        ("Return-Path: a", .invalidReturnPath(.missingAngleBrackets("a"))),
        ("Return-Path: <>", .misplacedField("Return-Path")),
        ("Return-Path: <>\r\n" + least, .misplacedField("Return-Path")),
        ("Return-Path: <>\r\n" + resent + received + least, .misplacedField("Return-Path")),
        ("Return-Path: <>\r\nReturn-Path: <>\r\n" + received + least, .misplacedField("Return-Path")),
        (least + "Return-Path: <>\r\n" + received, .misplacedField("Return-Path")),
        (resent + received + "Resent-To: a@b\r\n" + least, .invalidResentBlock(.missingResentDate("Resent-To:a@b\n"))),
        (resent + "Return-Path: <>\r\n" + received + "Resent-To: a@b\r\n" + least, .invalidResentBlock(.missingResentDate("Resent-To:a@b\n"))),
        (least + "Keywords: a, b\u{1}\r\n", .invalidFieldFormat("Keywords", "b\u{1}")),
    ]

    @Test(arguments: refused)
    func `text that is no header is refused and named`(_ text: String, _ error: Fields.Error) {
        #expect(throws: error) { try Fields(ascii: [Byte](utf8: text)) }
        #expect(Fields(rawValue: text) == nil)
    }

    @Test
    func `a return path and its received field may have another field between them`() throws {
        let text = "Return-Path: <>\r\nX-Other: 1\r\n" + Self.received + Self.least
        #expect(try Fields(ascii: [Byte](utf8: text)).receivedFields.count == 1)
    }

    @Test
    func `other fields, lines without a colon and empty lists are passed over`() throws {
        let text = "no colon\r\nX-Other: 1\r\n" + Self.least + "To: ,\r\nIn-Reply-To: text\r\nReferences: text <1@b>\r\n"
        #expect(try Fields(ascii: [Byte](utf8: text)).description == Self.least + "References: <1@b>\r\n")
    }

    @Test(arguments: ["Subject: a\r\n \tb", "Subject: a\n\t\tb", "SUBJECT :a\r\n \tb\r\n"])
    func `a folded line gives one space for its first blank`(_ line: String) throws {
        #expect(try Fields(ascii: [Byte](utf8: Self.least + line)).subject == "a \tb")
    }

    @Test
    func `a carriage return alone ends no line`() {
        #expect(throws: Fields.Error.invalidFieldFormat("Subject", "a\rb")) {
            try Fields(ascii: [Byte](utf8: Self.least + "Subject: a\rb\r\n"))
        }
    }
}
