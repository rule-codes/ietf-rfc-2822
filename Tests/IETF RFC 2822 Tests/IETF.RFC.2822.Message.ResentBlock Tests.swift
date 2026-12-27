import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.Message.ResentBlock Tests` {
    typealias ResentBlock = IETF.RFC.`2822`.Message.ResentBlock

    static let date = "Resent-Date: 1 Jan 2024 10:00 +0000\r\n"

    static let refused: [(String, ResentBlock.Error)] = [
        ("", .empty),
        ("\u{E9}", .missingResentDate("\u{E9}")),
        ("Resent-From: a@b", .missingResentDate("Resent-From: a@b")),
        (date, .missingResentFrom(date)),
        ("Resent-Date: x", .invalidTimestamp(.invalidFormat("x"))),
        ("Resent-From: a", .invalidMailbox(.invalidAddrSpec(.missingAtSign("a")))),
        ("Resent-Sender: a", .invalidMailbox(.invalidAddrSpec(.missingAtSign("a")))),
        ("Resent-To: a@b, c ", .invalidAddress("Resent-To", value: "c")),
        ("Resent-Cc: c", .invalidAddress("Resent-Cc", value: "c")),
        ("Resent-Bcc: c", .invalidAddress("Resent-Bcc", value: "c")),
        ("Resent-Message-ID: <a>", .invalidMessageID(.missingAtSign("<a>"))),
    ]

    @Test(arguments: refused)
    func `text that is no resent block is refused and named`(_ text: String, _ error: ResentBlock.Error) {
        #expect(throws: error) { try ResentBlock(ascii: [Byte](utf8: text)) }
    }

    @Test
    func `other lines and empty places in a list are passed over`() throws {
        let text = "no colon\r\nX-Other: 1\r\n\(Self.date) RESENT-FROM : ,a@b,, c@d\nResent-To: ,\r\nResent-Cc: ,e@f"
        let written = "Resent-Date: 01 Jan 2024 10:00:00 +0000\r\nResent-From: a@b, c@d\r\nResent-Cc: e@f\r\n"
        #expect(try ResentBlock(ascii: [Byte](utf8: text)).description == written)
    }
}
