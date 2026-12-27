import ASCII
import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.Message.Received Tests` {
    typealias Received = IETF.RFC.`2822`.Message.Received

    static let refused: [(String, Received.Error)] = [
        ("", .empty),
        ("\u{E9}", .missingSemicolon("\u{E9}")),
        ("by a", .missingSemicolon("by a")),
        ("by a;", .missingTimestamp("by a;")),
        ("by a; \t", .missingTimestamp("by a; \t")),
        ("by a; x", .invalidTimestamp(.invalidFormat("x"))),
        ("by a\r\nBcc:; 1 Jan 2024 10:00 +0000", .invalidNameValuePair(.invalidValue("a\r\nBcc:"))),
        ("b\ry a; 1 Jan 2024 10:00 +0000", .invalidNameValuePair(.invalidName("b\ry"))),
    ]

    @Test(arguments: refused)
    func `text that is no received field is refused and named`(_ text: String, _ error: Received.Error) {
        #expect(throws: error) { try Received(ascii: [Byte](utf8: text)) }
    }

    @Test(arguments: [
        ("from a \t by b ;\t1 Jan 2024 10:00 +0000 ", "from a by b; 01 Jan 2024 10:00:00 +0000"),
        ("from a by;1 Jan 2024 10:00 +0000", "from a by; 01 Jan 2024 10:00:00 +0000"),
        (";1 Jan 2024 10:00 +0000", "; 01 Jan 2024 10:00:00 +0000"),
    ])
    func `a received field is written in one form, in octets and in codes`(_ text: String, _ written: String) throws {
        let received = try Received(ascii: [Byte](utf8: text))
        #expect(received.description == written)
        #expect(String(received) == written)
        var codes: [ASCII.Code] = []
        Received.serialize(received, into: &codes)
        #expect(String(ascii: codes) == written)
    }
}
