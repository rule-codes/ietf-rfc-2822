import ASCII
import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.Message.Path Tests` {
    typealias Path = IETF.RFC.`2822`.Message.Path

    static let refused: [(String, Path.Error)] = [
        ("", .empty),
        (" \t", .empty),
        ("<\u{E9}@b>", .missingAngleBrackets("<\u{E9}@b>")),
        ("<a@b", .missingAngleBrackets("<a@b")),
        ("a@b>", .missingAngleBrackets("a@b>")),
        ("<a>", .invalidAddrSpec(.missingAtSign("a"))),
    ]

    @Test(arguments: refused)
    func `text that is no path is refused and named`(_ text: String, _ error: Path.Error) {
        #expect(throws: error) { try Path(ascii: [Byte](utf8: text)) }
    }

    @Test(arguments: [(" \t<a@b>\t ", "<a@b>"), ("<>", "<>")])
    func `a path is written without the space around it, in octets and in codes`(_ text: String, _ written: String) throws {
        let path = try Path(ascii: [Byte](utf8: text))
        #expect(String(path) == written)
        var codes: [ASCII.Code] = []
        Path.serialize(path, into: &codes)
        #expect(String(ascii: codes) == written)
    }
}
