import IETF_RFC_2822
import Testing

@Suite
struct `IETF.RFC.2822.Message.ID Tests` {
    typealias ID = IETF.RFC.`2822`.Message.ID

    static let refused: [(String, ID.Error)] = [
        ("", .empty),
        (" \t", .empty),
        ("<\u{E9}@b>", .missingAngleBrackets("<\u{E9}@b>")),
        ("<a@b", .missingAngleBrackets("<a@b")),
        ("a@b>", .missingAngleBrackets("a@b>")),
        ("<a>", .missingAtSign("<a>")),
        ("<@b>", .invalidIdLeft("")),
        ("<a@>", .invalidIdRight("")),
        ("<a..a@b>", .invalidIdLeft("a..a")),
        ("<a@b.>", .invalidIdRight("b.")),
        ("<a@[b>", .invalidIdRight("[b")),
        ("<\"\\\r\"@b>", .invalidIdLeft("\"\\\r\"")),
        (#"<"a\"@b>"#, .invalidIdLeft(#""a\""#)),
        (#"<"a@b">"#, .missingAtSign(#"<"a@b">"#)),
        (#"<"a"b@c>"#, .invalidIdLeft(#""a"b"#)),
    ]

    @Test(arguments: refused)
    func `text that is no message id is refused and named`(_ text: String, _ error: ID.Error) {
        #expect(throws: error) { try ID(ascii: [Byte](utf8: text)) }
        #expect(ID(rawValue: text) == nil)
    }

    @Test(arguments: [#""a@b""#, #""a\"@b""#, #""a\\""#])
    func `an id with a quoted left side is read back from its own text`(_ left: String) throws {
        let id = try ID(idLeft: left, idRight: "c")
        let read = try ID(ascii: [Byte](utf8: id.description))
        #expect(read == id)
        #expect(read.idLeft == left)
    }

    private static func isTaken(left: String, right: String) -> Bool {
        do throws(ID.Error) {
            _ = try ID(idLeft: left, idRight: right)
            return true
        } catch {
            return false
        }
    }

    @Test(arguments: UInt8(0)...127)
    func `a quoted left side and a literal right side take the octets they may hold`(_ octet: UInt8) {
        let character = String(UnicodeScalar(octet))
        let isPrintable = (32...126).contains(octet)
        #expect(Self.isTaken(left: "\"\(character)\"", right: "b") == (isPrintable && octet != 34 && octet != 92))
        #expect(Self.isTaken(left: "\"\\\(character)\"", right: "b") == ![0, 10, 13].contains(octet))
        #expect(Self.isTaken(left: "a", right: "[\(character)]") == (isPrintable && ![32, 91, 92, 93].contains(octet)))
    }
}
